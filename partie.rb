# Logique indépendante de l'interface du jeu.
class Partie
  attr_reader :nom, :niveau, :erreurs, :lettres_trouvees, :lettres_jouees, :max_erreurs

  LETTRE_JOUABLE = /\A[a-z]\z/.freeze

  def self.normaliser(texte)
    texte.to_s.downcase.unicode_normalize(:nfd).gsub(/\p{Mn}/, "")
  end

  def initialize(nom, niveau:, max_erreurs: 12, erreurs: 0, lettres_trouvees: [], lettres_jouees: [])
    raise ArgumentError, "Le mot ne peut pas être vide" if nom.to_s.strip.empty?

    @nom = nom.downcase
    @nom_normalise = self.class.normaliser(@nom)
    raise ArgumentError, "Le mot ne contient aucune lettre jouable" if @nom_normalise.empty?

    @niveau = niveau
    @max_erreurs = max_erreurs
    @erreurs = erreurs
    @lettres_trouvees = lettres_trouvees.dup
    @lettres_jouees = lettres_jouees.dup

    # Lettres réellement jouables du mot (a-z après normalisation).
    # Précalculé : évite de refaire le filtrage à chaque appel de gagne?.
    @lettres_du_mot = @nom_normalise.chars.uniq.select { |c| c.match?(LETTRE_JOUABLE) }.freeze
  end

  def mot_masque
    trouvees = self.class.normaliser(@lettres_trouvees.join)
    @nom.chars.map do |lettre|
      norm = self.class.normaliser(lettre)
      # Les caractères non jouables (œ, apostrophe, tiret…) sont toujours visibles,
      # sinon un mot comme "cœur" resterait masqué sur le "œ" même après victoire.
      if norm.match?(LETTRE_JOUABLE) && !trouvees.include?(norm)
        "_"
      else
        lettre
      end
    end.join(" ")
  end

  # Résultats possibles : :trouve, :gagne, :rate, :perdu, :deja_joue, :invalide
  def jouer_lettre(lettre)
    lettre = self.class.normaliser(lettre.to_s.strip)
    return :invalide unless lettre.match?(LETTRE_JOUABLE)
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
    (@lettres_trouvees.uniq & @lettres_du_mot).length == @lettres_du_mot.length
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