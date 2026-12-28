# Génération de l'illustration SVG du cube en 12 arêtes.
module Cube
  ARETES = [
    [30, 70, 130, 70], [130, 70, 130, 170], [130, 170, 30, 170], [30, 170, 30, 70],
    [70, 30, 170, 30], [170, 30, 170, 130], [170, 130, 70, 130], [70, 130, 70, 30],
    [30, 70, 70, 30], [130, 70, 170, 30], [30, 170, 70, 130], [130, 170, 170, 130]
  ].freeze

  def self.svg(erreurs)
    erreurs = [[erreurs.to_i, 0].max, ARETES.length].min
    lignes = ARETES.each_with_index.map do |(x1, y1, x2, y2), i|
      classe = if i < erreurs - 1
                 "arete arete-visible"
               elsif i == erreurs - 1 && erreurs.positive?
                 "arete arete-nouvelle"
               else
                 "arete arete-cachee"
               end
      %(<line x1="#{x1}" y1="#{y1}" x2="#{x2}" y2="#{y2}" class="#{classe}" />)
    end.join("\n    ")
    <<~SVG
      <svg viewBox="0 0 200 200" class="cube" role="img" aria-label="Cube, #{erreurs} arêtes visibles" xmlns="http://www.w3.org/2000/svg">
        #{lignes}
      </svg>
    SVG
  end
end
