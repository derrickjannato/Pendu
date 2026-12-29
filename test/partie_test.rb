require "minitest/autorun"
require_relative "../partie"

class PartieTest < Minitest::Test
  def partie(mot, **options) = Partie.new(mot, niveau: "1", **options)

  def test_victoire
    jeu = partie("chat")
    %w[c h a].each { |l| assert_equal :trouve, jeu.jouer_lettre(l) }
    assert_equal :gagne, jeu.jouer_lettre("t")
  end

  def test_defaite
    jeu = partie("chat", max_erreurs: 2)
    assert_equal :rate, jeu.jouer_lettre("z")
    assert_equal :perdu, jeu.jouer_lettre("x")
  end

  def test_lettre_deja_jouee_et_invalide
    jeu = partie("chat")
    jeu.jouer_lettre("c")
    assert_equal :deja_joue, jeu.jouer_lettre("C")
    assert_equal :invalide, jeu.jouer_lettre("12")
  end

  def test_accents
    jeu = partie("café")
    jeu.jouer_lettre("e")
    assert_equal "_ _ _ é", jeu.mot_masque
  end
end
