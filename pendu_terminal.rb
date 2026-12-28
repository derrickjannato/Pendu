# Version autonome en terminal : ruby pendu_terminal.rb
MAX_ERREURS = 12
NIVEAUX = {
  "1" => { nom: "Facile", mots: %w[chat lune pain arbre table porte fête café] },
  "2" => { nom: "Moyen", mots: %w[banane maison jardin cuisine fenêtre éléphant garçon] },
  "3" => { nom: "Difficile", mots: %w[ordinateur chocolat montagne crocodile architecture développeur encyclopédie] }
}.freeze

def normaliser(texte) = texte.to_s.downcase.unicode_normalize(:nfd).gsub(/\p{Mn}/, "")

def mot_masque(nom, lettres_trouvees)
  nom.chars.map { |lettre| lettres_trouvees.include?(normaliser(lettre)) ? lettre : "_" }.join(" ")
end

def dessiner_cube(erreurs)
  grille = Array.new(9) { Array.new(10, " ") }
  aretes = [
    ["-", (4..8).map { |c| [1, c] }], ["|", (1..5).map { |r| [r, 8] }],
    ["-", (4..8).map { |c| [5, c] }], ["|", (1..5).map { |r| [r, 4] }],
    ["/", [[4, 1], [3, 2], [2, 3], [1, 4]]], ["/", [[4, 5], [3, 6], [2, 7], [1, 8]]],
    ["/", [[8, 1], [7, 2], [6, 3], [5, 4]]], ["/", [[8, 5], [7, 6], [6, 7], [5, 8]]],
    ["-", (1..5).map { |c| [4, c] }], ["|", (4..8).map { |r| [r, 5] }],
    ["-", (1..5).map { |c| [8, c] }], ["|", (4..8).map { |r| [r, 1] }]
  ]
  aretes.first([[erreurs, 0].max, MAX_ERREURS].min).each do |caractere, points|
    points.each { |r, c| grille[r][c] = caractere }
    grille[points.first[0]][points.first[1]] = "+"
    grille[points.last[0]][points.last[1]] = "+"
  end
  grille.map(&:join).join("\n")
end

def jouer(nom)
  nom_normalise = normaliser(nom)
  erreurs = 0
  trouvees = []
  jouees = []
  until erreurs >= MAX_ERREURS || trouvees.uniq.length == nom_normalise.chars.uniq.length
    puts "\n#{dessiner_cube(erreurs)}\n#{mot_masque(nom, trouvees)}"
    puts "Erreurs : #{erreurs}/#{MAX_ERREURS}"
    print "Entre une lettre (ou q pour quitter) : "
    entree = gets
    return if entree.nil?
    lettre = normaliser(entree.strip)
    return if lettre == "q"
    unless lettre.match?(/\A[a-z]\z/)
      puts "Saisie invalide."
      next
    end
    if jouees.include?(lettre)
      puts "Tu as déjà joué cette lettre."
      next
    end
    jouees << lettre
    if nom_normalise.include?(lettre)
      trouvees << lettre
      puts "Bien joué, cette lettre est dans le mot."
    else
      erreurs += 1
      puts "Raté, cette lettre n'est pas dans le mot."
    end
  end
  gagne = trouvees.uniq.length == nom_normalise.chars.uniq.length
  puts "\n#{dessiner_cube(erreurs)}"
  puts gagne ? "Bravo ! Le mot était : #{nom}" : "Perdu ! Le mot était : #{nom}"
end

if $PROGRAM_NAME == __FILE__
  puts "Choisis un niveau :"
  NIVEAUX.each { |code, niveau| puts "  #{code}. #{niveau[:nom]}" }
  print "Ton choix : "
  choix = gets&.strip
  if NIVEAUX.key?(choix)
    jouer(NIVEAUX[choix][:mots].sample)
  else
    warn "Niveau invalide."
    exit 1
  end
end
