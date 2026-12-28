require "sinatra"
require "sinatra/reloader" if development?
require "json"
require_relative "partie"
require_relative "cube"

enable :sessions
set :session_secret, ENV.fetch("SESSION_SECRET", "pendu-session-secret-a-remplacer-en-production-2026")
set :bind, ENV.fetch("HOST", "127.0.0.1")
set :port, ENV.fetch("PORT", 4567).to_i

MAX_ERREURS = 12
NIVEAUX = {
  "1" => { nom: "Facile", mots: %w[chat lune pain arbre table porte fête café] },
  "2" => { nom: "Moyen", mots: %w[banane maison jardin cuisine fenêtre éléphant garçon] },
  "3" => { nom: "Difficile", mots: %w[ordinateur chocolat montagne crocodile architecture développeur encyclopédie] }
}.freeze
SCORES_FILE = File.join(__dir__, "scores.json")

helpers do
  def niveaux = NIVEAUX

  def partie_depuis_session
    Partie.new(session[:nom], niveau: session[:niveau], erreurs: session[:erreurs] || 0,
               lettres_trouvees: session[:lettres_trouvees] || [], lettres_jouees: session[:lettres_jouees] || [])
  end

  def sauver_partie(partie)
    session[:erreurs] = partie.erreurs
    session[:lettres_trouvees] = partie.lettres_trouvees
    session[:lettres_jouees] = partie.lettres_jouees
  end

  def lire_scores
    return [] unless File.exist?(SCORES_FILE)
    JSON.parse(File.read(SCORES_FILE), symbolize_names: true)
  rescue JSON::ParserError, Errno::EACCES
    []
  end

  def enregistrer_score(partie)
    scores = lire_scores
    scores << { resultat: partie.resultat, niveau: partie.niveau, mot: partie.nom,
                erreurs: partie.erreurs, date: Time.now.strftime("%Y-%m-%d %H:%M") }
    File.write(SCORES_FILE, JSON.pretty_generate(scores))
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
  session[:dernier_statut] = partie.jouer_lettre(params[:lettre]).to_s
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
  @resultat, @nom, @erreurs, @niveau = session.values_at(:resultat, :nom, :erreurs, :niveau)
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
