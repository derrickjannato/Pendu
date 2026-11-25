nom = "chat".downcase
puts "le mot #{nom} contient #{nom.length}"
print "Entrez une lettre "
lettres_jouees << []
lettre = gets.chomp.downcase 
if lettres_jouees.include?(lettre)
  puts "Tu as deja joué cette lettre"
puts lettres_jouees.inspect
if nom.include?(lettre)
  puts "Oui la lettre est bien presente"
else 
  puts "La lettre n'existe pas"
end 