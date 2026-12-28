erreur = 0
max_erreurs = 12

def normaliser(s)
  s.downcase.unicode_normalize(:nfd).gsub(/\p{Mn}/, "")
end

NIVEAUX = {
  "1" => { nom: "Facile",    mots: ["chat", "lune", "pain", "arbre", "table", "porte", "fête", "café"] },
  "2" => { nom: "Moyen",     mots: ["banane", "maison", "jardin", "cuisine", "fenêtre", "éléphant", "garçon"] },
  "3" => { nom: "Difficile", mots: ["ordinateur", "chocolat", "montagne", "crocodile", "architecture", "développeur", "encyclopédie"] }
}

print "Choisissez un niveau (1, 2 ou 3) : "
niveau = gets.chomp

if NIVEAUX.key?(niveau)
  mots = NIVEAUX[niveau][:mots]
  nom  = mots.sample.downcase
  nom_normalise = normaliser(nom)
else
  puts "Niveau invalide"
  exit
end

#puts "le mot #{nom} contient #{nom.length}"
#print "_" for i in range(nom.length)
lettres_trouvees = []
lettres_jouees = []
gagne = false

while erreur < max_erreurs
  mot_masque = nom.chars.map do |lettre|
  if lettres_trouvees.include?(normaliser(lettre))
    lettre          
  else
    "_"
  end
end
puts mot_masque.join(" ")
  
  puts "le nombre d'erreurs que vous aviez faite est de #{erreur}/#{max_erreurs}"
  print "Entrez une lettre "
  lettre = normaliser(gets.chomp.downcase.strip)
  if !lettre.match?(/\A[a-z]\z/)
    puts "Saisie invalide"
    next
  
  elsif lettres_jouees.include?(lettre)     # 1. déjà joué ?
    puts "Tu as deja joué cette lettre"

  elsif nom_normalise.include?(lettre)      # 2. dans le mot ? (normalisé !)
    puts "Oui la lettre est bien presente"
    lettres_jouees << lettre
    lettres_trouvees << lettre

    if lettres_trouvees.length == nom_normalise.chars.uniq.length
      puts "Félicitations vous avez trouvé le mot #{nom}"
      gagne = true
      break
    end

  else                                      # 3. absente
    puts "La lettre n'existe pas"
    lettres_jouees << lettre
    erreur += 1
  end
end
if !gagne
  puts "Vous avez perdu le mot était #{nom}"
end
puts "le nombre de lettre jouées est de #{lettres_jouees.length}"
puts lettres_jouees.inspect
puts lettres_trouvees.inspect
