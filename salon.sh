#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~"
echo -e "\nWelcome to My Salon, how can I help you?"

while true
do
  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")

  echo "$SERVICES" | while IFS="|" read -r SERVICE_ID SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done

  read -r SERVICE_ID_SELECTED || exit 0

  if [[ $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id::text = '$SERVICE_ID_SELECTED'")

    if [[ -n $SERVICE_NAME ]]
    then
      break
    fi
  fi

  echo -e "\nI could not find that service. What would you like today?"
done

echo -e "\nWhat's your phone number?"
read -r CUSTOMER_PHONE || exit 0

PHONE_SQL=${CUSTOMER_PHONE//\'/\'\'}

CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$PHONE_SQL'")

if [[ -z $CUSTOMER_NAME ]]
then
  echo -e "\nI don't have a record for that phone number, what's your name?"
  read -r CUSTOMER_NAME || exit 0

  NAME_SQL=${CUSTOMER_NAME//\'/\'\'}

  $PSQL "INSERT INTO customers(phone, name) VALUES('$PHONE_SQL', '$NAME_SQL')" > /dev/null
fi

CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$PHONE_SQL'")

echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read -r SERVICE_TIME || exit 0

TIME_SQL=${SERVICE_TIME//\'/\'\'}

if $PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$TIME_SQL')" > /dev/null
then
  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
else
  exit 1
fi

exit 0