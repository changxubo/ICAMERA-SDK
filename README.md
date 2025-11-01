# ICAMERA DEMO
## RTSP Stream Address
```bash
rtsp://127.0.0.1:30554/live/icamera
```
## Install Dependencies
```bash
sudo apt update
sudo apt install libxcb-util-dev libxcb-icccm4-dev libxcb-image0-dev libxcb-keysyms1-dev libxcb-render-util0-dev libxcb-xinerama0-dev
sudo apt install qtbase5-dev qtchooser qt5-qmake qtbase5-dev-tools
```

## Build and Run
```bash

sudo chmod 777 ~/icamera_demo
sudo chmod 777 ~/icamera_demo/ConsumerMosaicDemo.sh
sudo chmod 777 ~/icamera_demo/ConsumerMosaicDemo
cd ~/icamera_demo
unzip libs_linux_x86_demo.zip -d ./
sudo ./ConsumerMosaicDemo.sh
``` 

## Install as a Systemd Service
```bash
sudo chmod +x /home/unitree/icamera_demo/auto_start.sh
sudo cp /home/unitree/icamera_demo/icamera.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable icamera.service
sudo systemctl start icamera.service
```

## Check Service Status
```bash
systemctl status icamera.service
journalctl -u icamera.service -f

#重启服务
systemctl restart icamera.service
```