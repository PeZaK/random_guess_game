#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME
 
# Look up user in the database
READ_USERNAME=$($PSQL "SELECT username FROM users WHERE username='$USERNAME'")
GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username='$USERNAME'")
BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")
 
# Generate a random number between 1 and 1000
RANDOM_NUMBER=$(( RANDOM % 1000 + 1 ))
 
if [[ -z $READ_USERNAME ]]; then
  # New user - store user in db
  $PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 0, 0)" > /dev/null
  echo -e "\nWelcome, $USERNAME! It looks like this is your first time here."
else
  # Existing user
  echo -e "\nWelcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Store number of guesses
NUMBER_OF_GUESSES=0
 
# Play the game
echo -e "\nGuess the secret number between 1 and 1000:"
read GUESS
 
# Validate input - must be an integer
while [[ ! $GUESS =~ ^[0-9]+$ ]]; do
  echo "That is not an integer, guess again:"
  read GUESS
done
 
while [[ $GUESS != $RANDOM_NUMBER ]]; do
  if [[ $GUESS -lt $RANDOM_NUMBER ]]; then
    echo "It's higher than that, guess again:"
  else
    echo "It's lower than that, guess again:"
  fi
  read GUESS
  # Validate input again inside loop
  while [[ ! $GUESS =~ ^[0-9]+$ ]]; do
    echo "That is not an integer, guess again:"
    read GUESS
  done
  NUMBER_OF_GUESSES=$(( NUMBER_OF_GUESSES + 1 ))
done
 
# Count the final correct guess
NUMBER_OF_GUESSES=$(( NUMBER_OF_GUESSES + 1 ))
 
echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $RANDOM_NUMBER. Nice job!"
 
# Update games played
GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username='$USERNAME'")
GAMES_PLAYED=$(( GAMES_PLAYED + 1 ))
$PSQL "UPDATE users SET games_played=$GAMES_PLAYED WHERE username='$USERNAME'" > /dev/null
 
# Update best game (lower is better; 0 means no best game recorded yet)
BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")
if [[ $BEST_GAME -eq 0 || $NUMBER_OF_GUESSES -lt $BEST_GAME ]]; then
  $PSQL "UPDATE users SET best_game=$NUMBER_OF_GUESSES WHERE username='$USERNAME'" > /dev/null
fi
