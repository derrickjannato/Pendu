require "minitest/autorun"
require_relative "../partie"

class TestPartie < Minitest::Test
  def test_normaliser_accents
    assert_equal "fenetre", Partie.normaliser("fenêtre")
    assert_equal "elephant", Partie.normaliser("Éléphant")
    assert_equal "garcon", Partie.normaliser("garçon")
    assert_equal "cafe", Partie.normaliser("café")
  end

  def test_mot_masque_initial
    assert_equal "_ _ _ _", Partie.new("chat", niveau: "1").mot_masque
  end

  def test_une_lettre_sans_accent_revele_les_variantes
    partie = Partie.new("café", niveau: "1")
    partie.jouer_lettre("e")
    assert_equal "_ _ f é", partie.mot_masque
  end

  def test_gagne
    partie = Partie.new("chat", niveau: "1")
    %w[c h a t].each { |lettre| partie.jouer_lettre(lettre) }
    assert partie.gagne?
    assert_equal "gagne", partie.resultat
  end

  def test_perdu_apres_douze_erreurs
    partie = Partie.new("chat", niveau: "1")
    %w[b d e f g i j k l m n o].each { |lettre| partie.jouer_lettre(lettre) }
    assert_equal 12, partie.erreurs
    assert_equal "perdu", partie.resultat
  end

  def test_deja_joue
    partie = Partie.new("chat", niveau: "1")
    assert_equal :trouve, partie.jouer_lettre("c")
    assert_equal :deja_joue, partie.jouer_lettre("c")
  end

  def test_saisie_invalide
    partie = Partie.new("chat", niveau: "1")
    assert_equal :invalide, partie.jouer_lettre("1")
    assert_equal :invalide, partie.jouer_lettre("ab")
  end
end
