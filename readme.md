# My Hangman Game

**KNOWN LIMITATION (v1) — hardcoded word list**
>
> The words are **not** loaded from a dictionary. They are a small,
> hand-picked list (~22 words total) hardcoded in `mots.rb`, with the
> level of each word decided by hand.
>
> **This is a deliberate, acknowledged limitation of v1.** It will be
> replaced later by a real dictionary with automatic difficulty
> classification, **without touching the base version** (see
> [Planned improvement (v2)](#planned-improvement-v2)).
>
> Until then, the game works, but you will see the same words come back
> quickly if you play several games in a row.

---

## The Story Behind the Game

Remember when we were kids, sitting with a piece of paper and a pen, trying
to guess a hidden word before the drawing was complete?

That was Hangman!

A simple game, but one that could keep us thinking, guessing, laughing, and
sometimes getting frustrated over a single letter.

I decided to bring that childhood classic back to life, this time with Ruby.

The idea is simple: the computer thinks of a secret word, and your job is to
uncover it, one letter at a time. Every correct guess brings you closer to
victory, while every wrong guess brings you one step closer to the end.

The word is hidden. Your lives are limited. Can you find the word before the
cube is complete?

Built With: **Ruby** (Sinatra for the web version)
Created By: **Derrick Jannato**

---

## How to run

The game itself is in French. Each wrong guess draws one of the 12 edges of
a cube.

```bash
bundle install
ruby app.rb            # web version: http://127.0.0.1:4567
ruby pendu_terminal.rb # terminal version
ruby test/partie_test.rb
