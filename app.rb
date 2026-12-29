require "sinatra"
require "sinatra/reloader" if development?
require "json"
require "securerandom"
require_relative "mots"
require_relative "partie"
require_relative "cube"

enable :sessions
set :session_secret, ENV.fetch("SESSION_SECRET") { SecureRandom.hex(64) }
set :bind, ENV.fetch("HOST", "127.0.0.1")
set :port, ENV.fetch("PORT", 4567).to_i

SCORES_FILE = File.join(__dir__, "scores.json")

helpers do
  def niveaux = NIVEAUX

  def partie_depuis_session
    Partie.new(
      session[:nom],
      niveau: session[:niveau],
      max_erreurs: MAX_ERREURS,
      erreurs: session[:erreurs] || 0,
      lettres_trouvees: session[:lettres_trouvees] || [],
      lettres_jouees: session[:lettres_jouees] || []
    )
  end

  def sauver_partie(partie)
    session[:erreurs] = partie.erreurs
    session[:lettres_trouvees] = partie.lettres_trouvees
    session[:lettres_jouees] = partie.lettres_jouees
  end

  # Lecture verrouillée (LOCK_SH) pour ne pas lire pendant une écriture.
  def lire_scores
    return [] unless File.exist?(SCORES_FILE)

    File.open(SCORES_FILE, "r") do |f|
      f.flock(File::LOCK_SH)
      content = f.read
      content.empty? ? [] : JSON.parse(content, symbolize_names: true)
    end
  rescue JSON::ParserError
    # Fichier abîmé : on le met de côté sans écraser, puis on repart de zéro.
    begin
      File.rename(SCORES_FILE, "#{SCORES_FILE}.#{Time.now.to_i}.bak")
    rescue SystemCallError
      # On ignore : tant pis pour le backup, on ne veut pas planter la requête.
    end
    []
  rescue Errno::EACCES, Errno::ENOENT
    []
  end

  # Écriture verrouillée (LOCK_EX) : lit, modifie, réécrit sous le même verrou.
  def enregistrer_score(partie)
    File.open(SCORES_FILE, File::RDWR | File::CREAT) do |f|
      f.flock(File::LOCK_EX)
      content = f.read
      scores =
        begin
          content.empty? ? [] : JSON.parse(content, symbolize_names: true)
        rescue JSON::ParserError
          []
        end

      scores << {
        resultat: partie.resultat,
        niveau: partie.niveau,
        mot: partie.nom,
        erreurs: partie.erreurs,
        date: Time.now.strftime("%Y-%m-%d %H:%M")
      }

      f.rewind
      f.truncate(0)
      f.write(JSON.pretty_generate(scores))
    end
  end
end

get "/" do
  session.clear
  erb :accueil
end

post "/choisir" do
  niveau = NIVEAUX[params[:niveau]]
  redirect "/" unless niveau

  session[:nom] = niveau[:mots].sample
  session[:niveau] = params[:niveau]
  session[:erreurs] = 0
  session[:lettres_trouvees] = []
  session[:lettres_jouees] = []
  session[:derniere_lettre] = session[:dernier_statut] = session[:resultat] = nil
  redirect "/jeu"
end

get "/jeu" do
  redirect "/" unless session[:nom]
  redirect "/resultat" if session[:resultat]
  @partie = partie_depuis_session
  erb :jeu
end

post "/jouer" do
  redirect "/" unless session[:nom]
  redirect "/resultat" if session[:resultat]

  partie = partie_depuis_session
  statut = partie.jouer_lettre(params[:lettre])
  session[:dernier_statut] = statut.to_s
  session[:derniere_lettre] = Partie.normaliser(params[:lettre].to_s.strip)
  sauver_partie(partie)

  if partie.terminee?
    session[:resultat] = partie.resultat
    enregistrer_score(partie)
    redirect "/resultat"
  else
    redirect "/jeu"
  end
end

get "/resultat" do
  redirect "/" unless session[:resultat]
  @resultat = session[:resultat]
  @nom = session[:nom]
  @erreurs = session[:erreurs]
  @niveau = session[:niveau]
  erb :resultat
end
get "/stats" do
  @scores = lire_scores
  @total = @scores.length
  @victoires = @scores.count { |s| s[:resultat] == "gagne" }
  @defaites = @total - @victoires
  @taux = @total.positive? ? (100.0 * @victoires / @total).round(1) : 0.0
  @par_niveau = @scores.group_by { |s| s[:niveau] }.transform_values(&:length)
  erb :stats
end