#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

# to delete data:
echo $($PSQL "TRUNCATE teams, games;")

# insert data from games.csv into the database
cat ./games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # skip first line (titles)
  if [[ $YEAR != 'year' ]]
  then
    echo -e "\n Year: $YEAR, Round: $ROUND, $WINNER vs. $OPPONENT Score: $WINNER_GOALS:$OPPONENT_GOALS"

    # get winner_id
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER';")
    
    # if not found
    if [[ -z $WINNER_ID ]]
    then
      INSERT_WINNER_TEAM=$($PSQL "INSERT INTO teams(name) VALUES('$WINNER')")
      # if inserted correctly
      if [[ $INSERT_WINNER_TEAM = 'INSERT 0 1' ]]
      then
        echo Inserted into teams: $WINNER
      fi
      # get the new team_id
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER'")
    fi

    # get opponent_id
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT';")
    
    # if not found
    if [[ -z $OPPONENT_ID ]]
    then
      INSERT_OPPONENT_TEAM=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')")
      # if inserted correctly
      if [[ $INSERT_OPPONENT_TEAM = 'INSERT 0 1' ]]
      then
        echo Inserted into teams: $OPPONENT
      fi
      # get the new team_id
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT'")
    fi

    # insert data
    INSERT_ROW_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) 
              VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)")
    if [[ $INSERT_ROW_RESULT = 'INSERT 0 1' ]]
    then
      echo Inserted row: $YEAR, $ROUND, $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS
    fi
  fi
done
