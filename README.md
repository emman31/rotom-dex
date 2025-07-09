# rotom-dex
It's Rotom!

# Installation (Dev env)
## Install Dependencies
```bash
sudo apt-get install apache2
sudo a2enmod proxy proxy_http ssl
```

## Create self-signed certificate.
```bash
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /etc/ssl/private/apache-selfsigned.key -out /etc/ssl/certs/apache-selfsigned.crt
```

## Copy our configs and enable the site
```bash
sudo cp rotom-dex.host.conf /etc/apache2/sites-available/rotom-dex.conf
sudo a2ensite rotom-dex
sudo systemctl restart apache2
```

## Install the project.
```bash
make install
```