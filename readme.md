My Hangman Game
The Story Behind the Game
Remember when we were kids, sitting with a piece of paper and a pen, trying to guess a hidden word before the drawing was complete?

That was Hangman!

A simple game, but one that could keep us thinking, guessing, laughing, and sometimes getting frustrated over a single letter.

I decided to bring that childhood classic back to life, this time with Ruby.

The idea is simple: the computer thinks of a secret word, and your job is to uncover it, one letter at a time. Every correct guess brings you closer to victory, while every wrong guess brings you one step closer to the end.

The word is hidden. Your lives are limited. Can you find the word before the cube is complete?

Built With
Ruby
Created By
Derrick Jannato

## How to run
The game itself is in French. Each wrong guess draws one of the 12 edges of a cube.

```
bundle install
ruby app.rb            # web version: http://127.0.0.1:4567
ruby pendu_terminal.rb # terminal version
ruby test/partie_test.rb
```
