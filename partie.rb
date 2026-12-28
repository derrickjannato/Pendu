# Logique indépendante de l'interface du jeu.
class Partie
  attr_reader :nom, :niveau, :erreurs, :lettres_trouvees, :lettres_jouees, :max_erreurs

  def self.normaliser(texte)
    texte.to_s.downcase.unicode_normalize(:nfd).gsub(/\p{Mn}/, "")
  end

  def initialize(nom, niveau:, max_erreurs: 12, erreurs: 0, lettres_trouvees: [], lettres_jouees: [])
    raise ArgumentError, "Le mot ne peut pas être vide" if nom.to_s.empty?

    @nom = nom.downcase
    @nom_normalise = self.class.normaliser(@nom)
    @niveau = niveau
    @max_erreurs = max_erreurs
    @erreurs = erreurs
    @lettres_trouvees = lettres_trouvees.dup
    @lettres_jouees = lettres_jouees.dup
  end

  def mot_masque
    @nom.chars.map do |lettre|
      self.class.normaliser(@lettres_trouvees.join).include?(self.class.normaliser(lettre)) ? lettre : "_"
    end.join(" ")
  end

  # Résultats possibles : :trouve, :gagne, :rate, :perdu, :deja_joue, :invalide
  def jouer_lettre(lettre)
    lettre = self.class.normaliser(lettre.to_s.strip)
    return :invalide unless lettre.match?(/\A[a-z]\z/)
    return :deja_joue if @lettres_jouees.include?(lettre)
    return :invalide if terminee?

    @lettres_jouees << lettre
    if @nom_normalise.include?(lettre)
      @lettres_trouvees << lettre
      gagne? ? :gagne : :trouve
    else
      @erreurs += 1
      perdu? ? :perdu : :rate
    end
  end

  def gagne?
    @lettres_trouvees.uniq.length == @nom_normalise.chars.uniq.length
  end

  def perdu?
    @erreurs >= @max_erreurs && !gagne?
  end

  def terminee?
    gagne? || perdu?
  end

  def resultat
    return "gagne" if gagne?
    return "perdu" if perdu?
    nil
  end
end
