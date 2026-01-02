#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

START_GAME(){
  echo Guess the secret number between 1 and 1000:
  SECRET_NUMBER="$(echo $((1 + $RANDOM % 1000)))"
  NUMBER_OF_GUESSES=0
  echo $SECRET_NUMBER
  while (( 1 == 1 ))
  do
    while read GUESS
    do
      if [[ ! $GUESS =~ ^[0-9]+$ ]]
        then
        echo That is not an integer, guess again:
      else
        break
      fi
    done
    if (( $GUESS > $SECRET_NUMBER ))
      then
      echo "It's lower than that, guess again:"
      ((NUMBER_OF_GUESSES++))
    elif (( $GUESS < $SECRET_NUMBER ))
      then
      echo "It's higher than that, guess again:"
      ((NUMBER_OF_GUESSES++))
    elif (( $GUESS == $SECRET_NUMBER ))
      then
      ((NUMBER_OF_GUESSES++))
      echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
      PREVIOUS_GAMES_PLAYED="$($PSQL "select games_played from users where username='$1';")"
      ((PREVIOUS_GAMES_PLAYED++))
      INSERT_GAMES_PLAYED="$($PSQL "update users set games_played = $PREVIOUS_GAMES_PLAYED where username = '$1';")"
      PREVIOUS_BEST_GAME="$($PSQL "select best_game from users where username='$1';")"
      if [[ -z $PREVIOUS_BEST_GAME ]] || (( NUMBER_OF_GUESSES < PREVIOUS_BEST_GAME ))
        then
        INSERT_BEST_GAME="$($PSQL "update users set best_game = $NUMBER_OF_GUESSES where username='$1';")"
      fi
      exit 0
    fi
  done
}

echo  Enter your username:
read USERNAME
USERNAME_RESULT="$($PSQL "select username from users where username='$USERNAME';")"
if [[ -z $USERNAME_RESULT ]]
  then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_NEW_USER_RESULT="$($PSQL "insert into users(username) values ('$USERNAME');")"
  START_GAME $USERNAME
else
  GAMES_PLAYED="$($PSQL "select games_played from users where username='$USERNAME';")"
  BEST_GAME="$($PSQL "select best_game from users where username='$USERNAME';")"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  START_GAME $USERNAME
fi