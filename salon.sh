#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon --tuples-only -c"
echo -e "\n~~~~~~~~ TAYLOR'S SALON ~~~~~~~~\n"
echo -e " Welcelcome to TAYLOR'S Salon, how can I help you?\n"

MAIN_MENU(){
  if [[ $1 ]]
  then
    echo -e "\n$1\n"
  fi
  echo "1) Cuts and styling"
  echo "2) Extensions"
  echo "3) Treatments"
  echo "4) Color"
  echo "5) Manicures"
  read SERVICE_ID_SELECTED
  case $SERVICE_ID_SELECTED in
    1|2|3|4|5) DO_SERVICE $SERVICE_ID_SELECTED;;
    *)  MAIN_MENU "I could not find that service. What would you like today?";;
  esac
}

DO_SERVICE(){
  # get customer phone
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  # get customer id
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")
  # if there is no customer whit this phone number
  if [[ -z $CUSTOMER_ID ]]
  then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    if [[ ${#CUSTOMER_NAME} -le 2 ]]
    then
      # send to main menu
      MAIN_MENU "The name must have more than 2 characters."
    else
      #insert new customer
      INSERT_NEW_CUSTOMER=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE');")  
      #get customer id
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")
      CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id=$CUSTOMER_ID;")
    fi
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$1;")
    echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
    read SERVICE_TIME
    if [[ ${#SERVICE_TIME} -le 4 ]]
    then
      #send to main menu
      MAIN_MENU "The appointment time must have more than 4 characters."
    else
      INSERT_NEW_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($(echo $CUSTOMER_ID | sed -r 's/^ *| *$//g'), $1, '$SERVICE_TIME');")
      echo -e "\nI have put you down for a $(echo $SERVICE_NAME | sed -r 's/^ *| *$//g') at $(echo $SERVICE_TIME | sed -r 's/^ *| *$//g'), $(echo $CUSTOMER_NAME | sed -r 's/^ *| *$//g')."
    fi
  fi
}

MAIN_MENU