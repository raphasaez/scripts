if [ -z "$1" ]; then
    echo "Uso: $0 <alvo>"
    echo "Ex: ./fast_scan.sh 192.168.15.10"
    exit 1
fi

output="fast_scan_${1}.txt"

echo "[+] Executando scan rápido em $1 ..."
nmap -T4 -F -oN "$output" "$1"
echo "[+] Concluído. Arquivo salvo como: $output"
