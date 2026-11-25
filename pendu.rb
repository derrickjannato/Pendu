max_erreurs = 12
erreur = 0

nom = "chat".downcase
puts "le mot #{nom} contient #{nom.length}"
lettres_jouees = []

while erreur < max_erreurs
  puts "le nombre d'erreurs que vous aviez faite est de #{erreur}/12"
  print "Entrez une lettre "
  lettre = gets.chomp.downcase.strip
  if lettre.match?(/\A[a-z]\z/) == false
    puts "Saisie invalide"
    next
  
  elsif lettres_jouees.include?(lettre)
    puts "Tu as deja joué cette lettre"

  elsif nom.include?(lettre)
    puts "Oui la lettre est bien presente"
    lettres_jouees << lettre
    
  else 
    puts "La lettre n'existe pas"
    lettres_jouees << lettre
    erreur += 1
  end
end
puts "le nombre de lettre jouées est de #{lettres_jouees.length}"
puts lettres_jouees.inspect