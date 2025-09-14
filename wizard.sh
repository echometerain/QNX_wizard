#!/system/bin/bash

dialog=./dialog

if [ "$(whoami)" != "root" ]; then
  echo "Please run as root";
  exit 1;
fi

$dialog --keep-tite --title "QNX Setup" --msgbox "Welcome to the QNX setup wizard. \
\n\nThis wizard will guide you through the initial configuration of your QNX system. \
\n\nPress OK to continue." 10 50;

$dialog --keep-tite --title "WiFi Setup" --yesno "Edit wpa_supplicant.conf manually? \
\n\nChoose for complex network setups." 0 0
if [ $? -eq 0 ]; then
  vim /boot/wpa_supplicant.conf
else
  $dialog --keep-tite --title "WiFi Setup" --inputbox "Enter your WiFi SSID:" 8 40 2> /tmp/ssid.txt
  ssid=$(< /tmp/ssid.txt)
  rm /tmp/ssid.txt
  
  $dialog --keep-tite --title "WiFi Setup" --menu "Select your WiFi Security Type:" 15 50 4 \
    "WPA-PSK" "WPA pre-shared key" \
    "WPA-EAP" "WPA using EAP authentication" \
    "NONE" "WPA is not used; plaintext or static WEP could be used" 2> /tmp/security_type.txt
  security_type=$(< /tmp/security_type.txt)
  rm /tmp/security_type.txt

  $dialog --keep-tite --title "WiFi Setup" --inputbox "Enter your WiFi Password:" 8 40 2> /tmp/wifi_pass.txt
  wifi_pass=$(< /tmp/wifi_pass.txt)
  rm /tmp/wifi_pass.txt
  cat << EOT >> /boot/wpa_supplicant.conf
ctrl_interface=/var/run/wpa_supplicant
eapol_version=1
fast_reauth=1

network={
  ssid="$ssid"
  key_mgmt=$security_type
  psk="$wifi_pass"
}
EOT
fi
 

$dialog --title "Root Login" --keep-tite --yesno "Enable root login over SSH?" 0 0
if [ $? -eq 0 ]; then
  if [ ! -f /etc/ssh/sshd_config ]; then
	mkdir -p /etc/ssh/
	echo "PermitRootLogin yes" > /etc/ssh/sshd_config
  else
	sed -i 's/PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
  fi
  
  slay -f sshd
  /system/bin/sshd -f /system/etc/ssh/sshd_config
fi

$dialog --title "Keyboard Layout" --keep-tite --yesno "Do you use the US 101-key keyboard layout?" 0 0
if [ $? -ne 0 ]; then
  $dialog --keep-tite --title "Keyboard Layout" --menu "Choose your keyboard layout:" 15 50 6 \
    "cs_CZ_102" "Czech 102 keys" \
    "da_DK_102" "Danish 102 keys" \
    "de_DE_102" "German 102 keys" \
    "en_CA_101" "English (Canada) 101 keys" \
    "en_Ca_101_dvorak" "English (Canada) 101 keys Dvorak" \
    "en_GB_102" "English (UK) 102 keys" \
    "en_US_101" "English (US) 101 keys" \
    "en_US_101_dvorak" "English (US) 101 keys Dvorak" \
    "es_ES_102" "Spanish 102 keys" \
    "fr_BE_102" "French (Belgium) 102 keys" \
    "fr_CA_102" "French (Canada) 102 keys" \
    "fr_CH_102" "French (Switzerland) 102 keys" \
    "fr_FR_102" "French (France) 102 keys" \
    "hr_HR_102" "Croatian 102 keys" \
    "it_IT_102" "Italian 102 keys" \
    "ja_JP_106" "Japanese 106 keys" \
    "nl_NL_102" "Dutch 102 keys" \
    "no_NO_102" "Norwegian 102 keys" \
    "pl_PL_102" "Polish 102 keys" \
    "pt_PT_102" "Portuguese 102 keys" \
    "se_SE_102" "Swedish 102 keys" \
    "sk_SK_102" "Slovak 102 keys" 2> /tmp/keyboard_layout.txt
  keyboard_layout=$(< /tmp/keyboard_layout.txt)
  rm /tmp/keyboard_layout.txt
  sed -i "s%keymap = /system/share/keyboard/en_US_101%keymap = /system/share/keyboard/$keyboard_layout%" /system/lib/graphics/rpi4-drm/graphics-rpi4.conf
fi

# lines=`drm-probe-displays | sed -n '/Mode/,/display/p' | sed '$d' | awk -F'[x ]' '{print "\""$4" x "$5" @ "$6"\" \""$4"p, "$6"fps\""}'`

# $dialog --keep-tite --title "Display Resolution" --menu "Choose your display resolution (display 1):" 0 0 0 $lines 2> /tmp/resolution.txt
# resolution=$(< /tmp/resolution.txt)
# rm /tmp/resolution.txt
# sed -i "s/  begin display 1\n    video-mode = 1920 x 1080 @ 60/  begin display 1\n    video-mode = $resolution" /system/lib/graphics/rpi4-drm/graphics-rpi4.conf


$dialog --keep-tite --title "QNX Setup Complete" --msgbox "Thank you for setting up QNX. \
\n\nPress OK to exit." 10 50;