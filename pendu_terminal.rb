# Version autonome en terminal : ruby pendu_terminal.rb
require_relative "partie"
require_relative "mots"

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

def jouer(nom, niveau)
  partie = Partie.new(nom, niveau: niveau, max_erreurs: MAX_ERREURS)
  until partie.terminee?
    puts "\n#{dessiner_cube(partie.erreurs)}\n#{partie.mot_masque}"
    puts "Erreurs : #{partie.erreurs}/#{MAX_ERREURS}"
    print "Entre une lettre (ou q pour quitter) : "
    entree = gets
    return if entree.nil? || Partie.normaliser(entree.strip) == "q"

    case partie.jouer_lettre(entree)
    when :invalide then puts "Saisie invalide."
    when :deja_joue then puts "Tu as déjà joué cette lettre."
    when :trouve, :gagne then puts "Bien joué, cette lettre est dans le mot."
    else puts "Raté, cette lettre n'est pas dans le mot."
    end
  end
  puts "\n#{dessiner_cube(partie.erreurs)}"
  puts partie.gagne? ? "Bravo ! Le mot était : #{nom}" : "Perdu ! Le mot était : #{nom}"
end

if $PROGRAM_NAME == __FILE__
  puts "Choisis un niveau :"
  NIVEAUX.each { |code, niveau| puts "  #{code}. #{niveau[:nom]}" }
  print "Ton choix : "
  choix = gets&.strip
  if NIVEAUX.key?(choix)
    jouer(NIVEAUX[choix][:mots].sample, choix)
  else
    warn "Niveau invalide."
    exit 1
  end
end
