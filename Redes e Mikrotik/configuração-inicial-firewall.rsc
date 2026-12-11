/ip firewall address-list
add address=192.168.1.0/24 list=ACESSOMK
add address=192.168.5.0/24 list=ACESSOMK
/interface list add name="WANs"
/interface list member add interface=ether1 list="WANs"
/interface bridge add name=bridge1
/interface list add name=LANs
/interface list member add interface=bridge1 list="LANs"
/ip neighbor discovery-settings set discover-interface-list=LANs
/ip dns set allow-remote-requests=yes
/ip firewall filter
add action=accept chain=input comment=\
    "ACEITA CONEXOES ESTABELECIDAS OU RELACIONADAS" connection-state=\
    established,related
add action=drop chain=input connection-state=invalid comment="DROP CONEXOES INVALIDAS INPUT"
add action=add-src-to-address-list address-list=PORTSCAN address-list-timeout=1w chain=input comment="PEGA MALANDRO (PORT SCAN) - SOMENTE WANs" dst-port=20-25,3389,465,587,1723,110,135,137-139,143,445,3306,161,1433 in-interface-list=WANs protocol=tcp
add action=add-src-to-address-list address-list=PORTSCAN address-list-timeout=1w chain=input comment="PSD(PORTSCAN DETECTION) SOMENTE WANs - TCP" in-interface-list=WANs protocol=tcp psd=21,3s,3,1
add action=add-src-to-address-list address-list=PORTSCAN address-list-timeout=1w chain=input comment="PSD(PORTSCAN DETECTION) SOMENTE WANs - UDP" in-interface-list=WANs protocol=udp psd=21,3s,3,1
add action=accept chain=input comment="ACEITA ACESSO AO ROTEADOR REDE LOCAL" \
    src-address-list=ACESSOMK in-interface-list=!WANs
add action=accept chain=input comment=\
    "ACEITA 50 PACOTES DE ICMP(PING) POR SEGUNDO" limit=50,50:packet protocol=\
    icmp
add action=accept chain=input comment="LIBERA VPN" dst-port=13231 in-interface-list=WANs protocol=\
    udp
add chain=input action=accept protocol=udp dst-port=1701,500,4500 in-interface-list=WANs comment="LIBERA L2TP/IPSEC"
add chain=input action=accept protocol=ipsec-esp in-interface-list=WANs comment="LIBERA IPSEC ESP"
add chain=input action=accept protocol=tcp dst-port=1194 in-interface-list=WANs comment="LIBERA OPENVPN"
add action=accept chain=forward connection-state=established,related comment="ACEITA CONEXOES ESTABELECIDAS OU RELACIONADAS FWD"
add action=drop chain=forward connection-state=invalid comment="DROP CONEXOES INVALIDAS FWD"
add action=drop chain=forward connection-state=new in-interface-list=WANs connection-nat-state=!dstnat comment="BLOQUEIA CONEXOES NOVAS DA INTERNET QUE NÃO SAO DSTNAT"
add action=drop chain=input comment="DROP GERAL"
/ip firewall nat
add action=masquerade chain=srcnat out-interface-list=WANs
/ipv6 firewall filter
add action=accept chain=input comment=\
    "ACEITA CONEXOEES ESTABELECIDAS E RELACIONADAS INPUT" connection-state=\
    established,related
add action=drop chain=input connection-state=invalid comment="DROP CONEXOES INVALIDAS"
add action=accept chain=input comment="ACEITA ICMPv6" protocol=icmpv6
add action=accept chain=input comment="LIBERA DHCP CLIENT" in-interface-list=\
    WANs protocol=udp src-port=547 dst-port=546
add action=accept chain=forward connection-state=established,related comment="ACEITA CONEXOES ESTABELECIDAS OU RELACIONADAS FWD"
add action=drop chain=forward connection-state=invalid comment="DROP CONEXOES INVALIDAS FWD"
add action=drop chain=forward comment=\
    "BLOQUEIA ACESSO DA INTERNET PELO IPV6 EM EQUIPAMENTOS LOCAIS" \
    connection-state=new in-interface-list=WANs
add chain=input action=accept in-interface-list=LANs comment="LIBERAR ACESSO IPV6 LAN"
add action=drop chain=input comment="DROP GERAL"
/ip firewall raw add chain=prerouting action=accept log=no log-prefix="" in-interface-list=!WANs src-address-list=ACESSOMK comment="LIBERA REDE LAN"
/ip firewall raw add chain=prerouting action=drop log=no log-prefix="" in-interface-list=WANs src-address-list=PORTSCAN comment="BLOQUEIA IPs PORTSCAN"