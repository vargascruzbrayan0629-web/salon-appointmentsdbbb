#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

MAIN_MENU() {
  # Si nos pasan un mensaje de error, lo mostramos
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  # 1. Obtener y mostrar los servicios disponibles
  SERVICES_LIST=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")
  echo "$SERVICES_LIST" | while read SERVICE_ID BAR SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done

  # 2. Leer la selección del usuario
  read SERVICE_ID_SELECTED

  # Validar que el input sea un número
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    MAIN_MENU "I could not find that service. What would you like today?"
  else
    # Verificar si el servicio seleccionado existe en la base de datos
    SERVICE_AVAILABLE=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

    # Si no existe el servicio, volver al menú principal
    if [[ -z $SERVICE_AVAILABLE ]]
    then
      MAIN_MENU "I could not find that service. What would you like today?"
    else
      # 3. Pedir el número de teléfono
      echo -e "\nWhat's your phone number?"
      read CUSTOMER_PHONE

      # Buscar el cliente existente por teléfono
      CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

      # Si el cliente no existe
      if [[ -z $CUSTOMER_NAME ]]
      then
        # Pedir nombre e insertarlo en la base de datos
        echo -e "\nI don't have a record for that phone number, what's your name?"
        read CUSTOMER_NAME
        INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
      fi

      # Obtener el customer_id
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

      # 4. Pedir la hora de la cita
      # Formateamos el nombre del servicio (quitando espacios extras)
      SERVICE_NAME_FORMATTED=$(echo $SERVICE_AVAILABLE | sed 's/ //g')
      CUSTOMER_NAME_FORMATTED=$(echo $CUSTOMER_NAME | sed 's/ //g')

      echo -e "\nWhat time would you like your $SERVICE_NAME_FORMATTED, $CUSTOMER_NAME_FORMATTED?"
      read SERVICE_TIME

      # Insertar la cita en la tabla appointments
      INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

      # Mensaje final de confirmación idéntico al exigido por freeCodeCamp
      echo -e "\nI have put you down for a $SERVICE_NAME_FORMATTED at $SERVICE_TIME, $CUSTOMER_NAME_FORMATTED."
    fi
  fi
}

MAIN_MENU