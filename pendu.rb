nom = "chat".downcase
puts "le mot #{nom} contient #{nom.length}"
print "Entrez une lettre "
lettre = gets.chomp.downcase 
lettres_jouees = []
if lettre.match?(/\A[a-z]\z/) == false
  puts "Saisie invalide"
elsif lettres_jouees.include?(lettre)
  puts "Tu as deja joué cette lettre"
elsif nom.include?(lettre)
  puts "Oui la lettre est bien presente"
  lettres_jouees << lettre
else 
  puts "La lettre n'existe pas"
  lettres_jouees << lettre
end
puts "le nombre de lettre jouées est de #{lettres_jouees.length}"
puts lettres_jouees.inspect