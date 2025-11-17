#!/bin/bash

# ================================
#  Ubuntu Pentest Target Installer
#  Modo: Mistura Realista + CTF
#  Pergunta antes de cada módulo
# ================================

banner() {
    echo "======================================"
    echo "   Ubuntu Pentest Target - Installer   "
    echo "======================================"
}

ask() {
    # $1 -> pergunta
    read -p "$1 (y/n): " choice
    case "$choice" in
        y|Y ) return 0 ;;
        n|N ) return 1 ;;
        * ) echo "Opção inválida."; ask "$1" ;;
    esac
}

update_system() {
    echo "[*] Atualizando repositórios..."
    apt update && apt upgrade -y
}

install_base_tools() {
    echo "[*] Instalando ferramentas básicas..."
    apt install -y net-tools curl wget unzip git python3 python3-pip
}

# -------------------------------------
# 1. DVWA + Apache + MariaDB
# -------------------------------------
install_dvwa() {
    echo "[+] Instalando DVWA..."

    apt install -y apache2 php php-cli php-mysqli libapache2-mod-php mariadb-server

    mysql -e "CREATE DATABASE dvwa;"
    mysql -e "CREATE USER 'dvwa'@'localhost' IDENTIFIED BY 'dvwa';"
    mysql -e "GRANT ALL PRIVILEGES ON dvwa.* TO 'dvwa'@'localhost';"

    cd /var/www/html
    git clone https://github.com/digininja/DVWA.git
    chown -R www-data:www-data DVWA

    echo "[✓] DVWA instalada em /var/www/html/DVWA"
}

# -------------------------------------
# 2. Mutillidae
# -------------------------------------
install_mutillidae() {
    echo "[+] Instalando Mutillidae..."

    apt install -y apache2 php php-cli php-mbstring php-xml

    cd /var/www/html
    git clone https://github.com/webpwnized/mutillidae.git
    chown -R www-data:www-data mutillidae

    echo "[✓] Mutillidae instalada em /var/www/html/mutillidae"
}

# -------------------------------------
# 3. bWAPP
# -------------------------------------
install_bwapp() {
    echo "[+] Instalando bWAPP..."

    cd /var/www/html
    wget https://sourceforge.net/projects/bwapp/files/bee-box/bWAPP-latest.zip -O bwapp.zip
    unzip bwapp.zip
    mv bWAPP bWAPP-app
    chown -R www-data:www-data bWAPP-app

    echo "[✓] bWAPP instalado em /var/www/html/bWAPP-app"
}

# -------------------------------------
# 4. SSH fraco
# -------------------------------------
install_weak_ssh() {
    echo "[+] Configurando SSH vulnerável..."
    apt install -y openssh-server

    sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
    sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config

    echo "root:root123" | chpasswd

    systemctl restart ssh

    echo "[✓] SSH fraco habilitado (root:root123)"
}

# -------------------------------------
# 5. FTP anônimo
# -------------------------------------
install_ftp() {
    echo "[+] Instalando FTP vulnerável..."
    apt install -y vsftpd

    cat <<EOF >/etc/vsftpd.conf
listen=YES
anonymous_enable=YES
local_enable=YES
write_enable=YES
anon_root=/var/ftp
EOF

    mkdir -p /var/ftp
    chmod 777 /var/ftp

    systemctl restart vsftpd
    echo "[✓] FTP anônimo ativo"
}

# -------------------------------------
# 6. Usuários fracos
# -------------------------------------
install_weak_users() {
    echo "[+] Criando usuários fracos..."

    for user in pedro maria test guest; do
        useradd "$user" -m -s /bin/bash
        echo "$user:123456" | chpasswd
    done

    echo "[✓] Usuários fracos criados (senha: 123456)"
}

# -------------------------------------
# 7. SMB vulnerável (Samba)
# -------------------------------------
install_vulnerable_smb() {
    echo "[+] Instalando Samba vulnerável..."

    apt install -y samba

    cat <<EOF >/etc/samba/smb.conf
[global]
map to guest = Bad User
server min protocol = NT1

[public]
path = /srv/smb-share
browsable = yes
writable = yes
guest ok = yes
read only = no
EOF

    mkdir -p /srv/smb-share
    chmod 777 /srv/smb-share

    systemctl restart smbd

    echo "[✓] SMB vulnerável habilitado"
}

# -------------------------------------
# 8. Desabilitar firewall
# -------------------------------------
disable_firewall() {
    echo "[!] Desabilitando firewall (só para LAB)"
    ufw disable
}

# -------------------------------------
# MAIN
# -------------------------------------

banner
update_system
install_base_tools

ask "Instalar DVWA?" && install_dvwa
ask "Instalar Mutillidae?" && install_mutillidae
ask "Instalar bWAPP?" && install_bwapp
ask "Ativar SSH fraco?" && install_weak_ssh
ask "Ativar FTP anônimo?" && install_ftp
ask "Criar usuários fracos?" && install_weak_users
ask "Habilitar SMB vulnerável?" && install_vulnerable_smb
ask "Desabilitar firewall (UFW)?" && disable_firewall

echo "======================================"
echo " Instalação concluída!"
echo " Alvo pronto para pentest na VM."
echo "======================================"
