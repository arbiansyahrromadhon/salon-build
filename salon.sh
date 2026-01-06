#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

# Fungsi untuk menampilkan daftar layanan
SHOW_SERVICES() {
  echo "Here are the services we offer:"
  echo "$($PSQL "SELECT service_id || ') ' || name FROM services ORDER BY service_id")"
}

# Tampilan awal
echo "Welcome to the Salon, how can I help you?"
SHOW_SERVICES

# Prompt untuk service_id
read SERVICE_ID_SELECTED

# Loop jika service_id salah
SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
while [[ -z $SERVICE_NAME ]]; do
  echo "I could not find that service. What would you like today?"
  SHOW_SERVICES
  read SERVICE_ID_SELECTED
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
done

# Prompt untuk nomor telepon
echo "What's your phone number?"
read CUSTOMER_PHONE

# Cek apakah customer sudah ada
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

# Jika belum ada, minta nama dan tambahkan ke customers
if [[ -z $CUSTOMER_ID ]]; then
  echo "I don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME
  $PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME','$CUSTOMER_PHONE')"
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
else
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id=$CUSTOMER_ID")
fi

# Prompt waktu appointment
echo "What time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME

# Masukkan appointment ke database
$PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')"

# Output akhir
echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
