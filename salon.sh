#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t -A -q -c"

# title line
echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

# printing out services until valid number entered

maxServiceNum="$($PSQL "SELECT MAX(service_id) FROM services;")"
minServiceNum="$($PSQL "SELECT MIN(service_id) FROM services;")"
SERVICE_ID_SELECTED=0

while [[ $SERVICE_ID_SELECTED -lt $minServiceNum || $SERVICE_ID_SELECTED -gt $maxServiceNum ]]
do
  # print out services
  echo "1) Manicure"
  echo "2) Pedicure"
  echo "3) Haircut"

  # process service number input
  read SERVICE_ID_SELECTED
  selectedService="$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")"
  if [[ -z $selectedService ]]
  then
    echo -e "\nI could not find that service. What would you like today?"
  fi
done

SERVICE_SELECTED="$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")"

echo -e "\nWhat's your phone number?"
read CUSTOMER_PHONE

CUSTOMER_NAME="$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE';")"

if [[ -z $CUSTOMER_NAME ]]
then
  echo -e "\nI don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME

  # add customer into customers table
  echo "$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME');")"
fi

CUSTOMER_ID="$($PSQL "SELECT customer_id FROM customers WHERE name='$CUSTOMER_NAME';")"

echo -e "\nWhat time would you like your cut, $CUSTOMER_NAME?"
read SERVICE_TIME

echo -e "\nI have put you down for a $SERVICE_SELECTED at $SERVICE_TIME, $CUSTOMER_NAME."

# add appointment to appointments table
ADD_APPOINTMENT="$($PSQL "INSERT INTO appointments(time, customer_id, service_id) VALUES('$SERVICE_TIME', $CUSTOMER_ID, $SERVICE_ID_SELECTED);")"