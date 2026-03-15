sudo apt update
sudo swapoff -a
sudo sed -i '/ swap / s/^\(.*\)$/#\1/g' /etc/fstab
sudo tee /etc/modules-load.d/containerd.conf <<EOF
overlay
br_netfilter
EOF

sudo modprobe overlay
sudo modprobe br_netfilter
sudo tee /etc/sysctl.d/kubernetes.conf <<EOF
net.bridge.bridge-nf-call-ip6tables = 1
net.bridge.bridge-nf-call-iptables = 1
net.ipv4.ip_forward = 1
EOF

sudo sysctl --system
sudo apt install -y ca-certificates curl gnupg lsb-release
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y containerd.io
containerd config default | sudo tee /etc/containerd/config.toml >/dev/null 2>&1
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml
sudo systemctl restart containerd
sudo systemctl enable containerd
sudo systemctl status containerd
sudo apt-get update
sudo apt-get install -y apt-transport-https ca-certificates curl gpg
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.33/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.33/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
sudo apt-get install -y kubelet=1.33.0-1.1 kubeadm=1.33.0-1.1 kubectl=1.33.0-1.1
sudo apt-mark hold kubelet kubeadm kubectl
sudo systemctl enable --now kubelet
vi kubeadm-config.yaml
sudo kubeadm init --config kubeadm-config.yaml
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config
export KUBECONFIG=/etc/kubernetes/admin.conf
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.28.0/manifests/calico.yaml
kubectl get svc
kubectl get nodes
kubectl delete node ip-172-31-29-76
kubectl get svc
kubectl get nodes
kubectl taint nodes ip-172-31-22-168 node.cloudprovider.kubernetes.io/uninitialized-
helm repo add aws-cloud-controller-manager https://kubernetes.github.io/cloud-provider-aws
snap install helm
snap install helm --classic
helm repo add aws-cloud-controller-manager https://kubernetes.github.io/cloud-provider-aws
helm repo update
vi aws-ccm-values.yaml
helm install aws-cloud-controller-manager aws-cloud-controller-manager/aws-cloud-controller-manager   --namespace kube-system   --create-namespace   --values aws-ccm-values.yaml
helm status aws-cloud-controller-manager -n kube-system
kubectl get svc
kubectl get pods -owide
kubectl get pods -n kube-system
helm repo add aws-ebs-csi-driver https://kubernetes-sigs.github.io/aws-ebs-csi-driver
helm repo update
helm install aws-ebs-csi-driver aws-ebs-csi-driver/aws-ebs-csi-driver   -n kube-system   --create-namespace
kubectl get pods -n kube-system
kubectl apply -k https://github.com/kubernetes-sigs/aws-efs-csi-driver/deploy/kubernetes/overlays/stable/?ref=master
kubectl get pods -n kube-system
helm repo add eks https://aws.github.io/eks-charts
helm repo update
helm install aws-load-balancer-controller eks/aws-load-balancer-controller -n kube-system --set clusterName=kubernetes --set serviceAccount.create=false --set serviceAccount.name=aws-load-balancer-controller
kubectl get pods -n kube-system
vi service.yaml
kubectl apply -f service.yaml
vi service.yaml
kubectl get pods -n kube-system
kubectl get svc -n kube-system | grep aws
kubectl logs -n kube-system deployment/aws-load-balancer-controller
kubectl rollout restart deployment aws-load-balancer-controller -n kube-system
kubectl logs -n kube-system deployment/aws-load-balancer-controller
helm uninstall aws-load-balancer-controller -n kube-system
helm install aws-load-balancer-controller eks/aws-load-balancer-controller -n kube-system --set clusterName=kubernetes --set serviceAccount.create=false --set serviceAccount.name=aws-load-balancer-controller
kubectl logs -n kube-system deployment/aws-load-balancer-controller
kubectl get pods -n kube-system | grep aws
helm repo add eks https://aws.github.io/eks-charts
helm repo update
kubectl describe deployment aws-load-balancer-controller -n kube-system
vi service.yaml
kubectl get deployment -n kube-system
vi nginx-deployment.yaml
vi service.yaml
vi nginx-service.yaml
kubectl apply -f nginx-deployment.yaml
kubectl get pods
kubectl apply -f nginx-service.yaml
kubectl get pods
kubectl get svc
kubectl get pods -n kube-system | grep load
kubectl get svc -n kube-system | grep aws
kubectl get endpoints -n kube-system aws-load-balancer-webhook-service
kubectl delete validatingwebhookconfiguration aws-load-balancer-webhook
kubectl apply -f nginx-service.yaml
helm uninstall aws-load-balancer-controller -n kube-system
helm repo add eks https://aws.github.io/eks-charts
helm repo update
kubectl get pods -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controlle
kubectl get svc -n kube-system aws-load-balancer-webhook-service
kubectl logs -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
kubectl rollout restart deployment aws-load-balancer-controller -n kube-system
kubectl apply -k "github.com/aws/eks-charts/stable/aws-load-balancer-controller/crds?ref=master"
kubectl get svc -n kube-system aws-load-balancer-webhook-service
helm install aws-load-balancer-controller eks/aws-load-balancer-controller   -n kube-system   --set clusterName=kubernetes   --set serviceAccount.create=false   --set serviceAccount.name=aws-load-balancer-controller
kubectl get svc -n kube-system aws-load-balancer-webhook-service
kubectl get pods -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controlle
kubectl apply -f nginx-service.yaml
kubectl get svc -n kube-system aws-load-balancer-webhook-service
vi nginx-service.yaml
vi nginx-dep.yaml
kubectl apply -f nginx-dep.yaml
kubectl get pods
kubectl get pods -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
kubectl describe pods nginx-deployment-96b9d695-wtp8w
kubectl taint nodes <control-plane-node-name> node-role.kubernetes.io/control-plane-
node-role.kubernetes.io/control-plane
kubectl taint nodes --all node-role.kubernetes.io/control-plane-
kubectl taint nodes --all node.cloudprovider.kubernetes.io/uninitialized-
kubectl get pods -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
kubectl get pods
kubectl get n
kubectl get pods
kubectl get nodes
kubectl get sc
kubectl get scv
kubectl get svc
kubectl get pods
kubectl get svc -n kube-system aws-load-balancer-webhook-service
vi nginx-dep.yaml
kubectl apply -f nginx-dep.yaml
kubectl get svc
kubectl taint nodes --all node-role.kubernetes.io/control-plane-
kubectl taint nodes --all node.cloudprovider.kubernetes.io/uninitialized-
kubectl get svc
kubectl apply -f nginx-dep.yaml
kubectl get pods
kubectl describe pod kubectl taint nodes --all node.cloudprovider.kubernetes.io/uninitialized-
kubectl describe pod nginx-deployment-96b9d695-x692g
kubectl delete pods --all
kubectl get pods
kubectl delete pods --all
kubectl get pods
kubectl delete pods --all
kubectl get pods
kubectl delete pods --all
kubectl get pods
kubectl apply -f nginx-dep.yaml
kubectl get svc
kubectl describe deployment aws-load-balancer-controller -n kube-system
kubectl logs -n kube-system deployment/aws-load-balancer-controller
kubectl get endpoints -n kube-system aws-load-balancer-webhook-service
kubectl get svc
kubectl get pods
vi nginx-dep.yaml
kubectl apply -f nginx-dep.yaml
kubectl get pods -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
# Check logs
kubectl logs -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller --tail=50
# Describe for events
kubectl describe pod -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
kubectl logs -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller --tail=50
kubectl get pods -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
kubectl get deployment -n kube-system aws-load-balancer-controller
kubectl get nodes
kubectl delete mutatingwebhookconfiguration aws-load-balancer-webhook
kubectl logs -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller --tail=50
kubectl apply -f nginx-dep.yaml
kubectl get nodes
kubectl get svc
kubectl get pods
kubectl get svc
kubectl get pods
kubectl get svc
vi install-istio.sh
chmod 777 install-istio.sh
./install-istio.sh
vi install-istio.sh
./install-istio.sh
vi install-istio.sh
kubectl delete validatingwebhookconfiguration istio-validator-istio-system
kubectl delete validatingwebhookconfiguration istiod-default-validator
vi install-istio.sh
./install-istio.sh
kubectl get svc
kubectl get ns
kubectl get svc -n istio-ingress
kubectl create namespace jenkins
kubectl get ns
vi jenkins-service.yml
kubectl apply -f jenkins-service.yml
vi gatway.yml
vi gateway.yml

kubectl apply -f  gateway.yml
kubectl apply -f gateway.yml
kubectl get svc
kubectl delete svc nginx-service
kubectl get svc
kubectl apply -f gateway.yml
kubectl get pods -n istio-system
kubectl delete validatingwebhookconfiguration istio-validator-istio-system
kubectl get validatingwebhookconfiguration | grep istio
kubectl get mutatingwebhookconfiguration | grep istio
kubectl get validatingwebhookconfiguration | grep istio
kubectl get mutatingwebhookconfiguration | grep istio
# Check what's wrong with istiod
kubectl get pods -n istio-system
kubectl describe pod -n istio-system -l app=istiod
kubectl logs -n istio-system -l app=istiod --tail=50
kubectl get pods -n istio-system
kubectl apply -f gateway.yml
ls
kubectl apply -f virtual-jenkins.yml 
kubectl get pods -n istio-system
kubectl get svc -n istio-system
kubectl get getway
kubectl get gateway -n jenkins
kubectl get vs -n jenkins
kubectl get pods -o wide
kubectl get svc
kubectl get endpoints
curl -v http://localhost:80
curl -v http://localhost:8080
kubectl get svc
ls
vi install-istio.sh 
vi virtual-jenkins.yml 
vi gat
vi gateway.yml 
kubectl get svc -n istio-ngress
kubectl get svc -n istio-ingress
vi liveness.yml
kubectl apply -f liveness.yml
kubectl get pods
kubectl describe pods liveness.yml 
kubectl describe pods liveness-exec
kubectl get pods
kubectl taint nodes --all node-role.kubernetes.io/control-plane-
kubectl taint nodes --all node.cloudprovider.kubernetes.io/uninitialized-
kubectl get nodes
kubectl taint nodes --all node.cloudprovider.kubernetes.io/uninitialized-
kubectl taint nodes ip-172-31-29-76 node.kubernetes.io/disk-pressure-
kubectl apply -f liveness.yml
kubectl describe pods liveness-exec
kubectl get pods
root@ip-172-31-12-178:~/jenkins-helm/templates# cat jenkins-deployment.yaml 
apiVersion: apps/v1
kind: Deployment
metadata:
spec:
------------------------------------------------------------------------------
root@ip-172-31-12-178:~/jenkins-helm/templates# cat jenkins-namespace.yaml 
apiVersion: v1
kind: Namespace
metadata:
--------------------------------------------------------------------------------------
root@ip-172-31-12-178:~/jenkins-helm/templates# cat jenkins-ingress.yaml 
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
spec:
-------------------------------------------------------------
root@ip-172-31-12-178:~/jenkins-helm/templates# cat jenkins-pvc.yaml 
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
spec:
---------------------------------------------------------------
root@ip-172-31-12-178:~/jenkins-helm/templates# cat jenkins-service.yaml 
apiVersion: v1
kind: Service
metadata:
spec:
--------------------------------------------------------------------------------------------------------------q
sudo su --
ls
sudo snap install helm --classic
ls
helm create jenkins-helm-chat
ls
cd jenkins-helm-chat/
treaa
tree
apt install tree
tree
cd charts/
ls
cd ../
ls
vi Chart.yaml 
ls
kubectl get pods
kubectl get all -A
kubectl get all -A | jenkins
kubectl get all -A | grep jenkins
kubectl delete all -A | grep jenkins
kubectl delete pods -n jenkins
kubectl delete pods --all  -n jenkins
kubectl get all -A | grep jenkins
kubectl get svc -A | grep jenkins
kubectl delete svc jenkins
kubectl delete svc jenkins -n jenkins
kubectl delete svc jenkins-service -n jenkins
kubectl get all -A | grep jenkins
kubectl get all -A 
kubectl get svc -A | grep jenkins
kubectl get pods -A | grep jenkins
kubectl delete namespace -n jenkins
kubectl get  namespace
kubectl delete namespace jenkins
kubectl get  namespace
kubectl get pods -A | grep jenkins
kubectl get all -A | grep jenkins
ls
L
ls
rm -rf charts/
cd templates/
rm -rf *
ls
vi jenkins-namespce.yml
kubectl get sc
kubectl get pods -n kube-system | grep ebs
vi ebs-storageclass.yaml
kubectl apply -f ebs-storageclass.yaml
kubectl get sc
L
ls
vi ebs-storageclass-pvc.yaml
cp ebs-storageclass-pvc.yaml jenkins-helm-chat/templates/
cd jenkins-helm-chat/templates/
ls
rm -ef ebs-storageclass-pvc.yaml 
rm -rf ebs-storageclass-pvc.yaml 
vi jenkins-pvc.yaml 
vi jenkins-service.yaml 
vi jenkins-ingress.yaml 
vi jenkins-deployment.yaml 
kubectl get all -n ingress-ngnix
kubectl get all -A | grep ingress
cd
L
ls
kubectl get pods -n ingress-nginx
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
helm install ingress-nginx ingress-nginx/ingress-nginx   --namespace ingress-nginx   --create-namespace
kubectl get svc -n ingress-nginx
vi  ingress-deploy.yaml
kubectl get pods -n ingress-nginx
kubectl apply -f ingress-deploy.yaml
kubectl get pods -n ingress-nginx
kubectl get all -A | grep ingress
kubectl get all -A | grep ingress-ngnix
kubectl get all -A | grep ingress-nginx
kubectl get svc -n  ingress-nginx
cd jenkins-helm-chat/
ls
>values.yaml 
ls
cat values.yaml 
ls
cd 
helm insatll jenkins-helm-chat jenkins-helm-chat
helm install jenkins-helm-chat jenkins-helm-chat
kubectl delete pod -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
helm install jenkins-helm-chat jenkins-helm-chat
helm delete jenkins-helm-chat jenkins-helm-chat
helm install jenkins-helm-chat jenkins-helm-chat
kubectl get validatingwebhookconfigurations | grep aws
kubectl delete validatingwebhookconfiguration ingress.k8s.aws/v1beta1
helm delete jenkins-helm-chat jenkins-helm-chat
helm install jenkins-helm-chat jenkins-helm-chat
helm ls -A
helm install jenkins-helm-chat jenkins-helm-chat --dry-run
helm delete jenkins-helm-chat jenkins-helm-chat
helm delete jenkins-helm-chat
helm ls -A
ls
kubectl get namespace -n
kubectl get namespace 
helm install jenkins-helm-chat ./jenkins-helm-chat --create-namespace -n my-jenkins --dry-rn
helm install jenkins-helm-chat ./jenkins-helm-chat --create-namespace -n my-jenkins --dry-run
helm install jenkins-helm-chat ./jenkins-helm-chat --create-namespace -n my-jenkins 
kubectl get validatingwebhookconfigurations | grep aws
kubectl delete pod -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
kubectl delete validatingwebhookconfiguration ingress.k8s.aws/v1beta1
helm delete jenkins-helm-chat
helm install jenkins-helm-chat ./jenkins-helm-chat --create-namespace -n my-jenkins 
kubectl get namespace 
helm delete jenkins-helm-chat
kubectl get namespace -n
kubectl get namespace
helm delete jenkins-helm-chat jenkins-helm-chat/
kubectl delete validatingwebhookconfiguration ingress.k8s.aws/v1beta1
kubectl get namespace 
kubectl delete pod -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
kubectl delete namespace my-jenkins
helm install jenkins-helm-chat ./jenkins-helm-chat --create-namespace -n my-jenkins 
kubectl delete namespace my-jenkins
kubectl get validatingwebhookconfigurations | grep aws
kubectl delete validatingwebhookconfiguration ingress.k8s.aws/v1beta1
kubectl delete pod -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
kubectl rollout restart deployment aws-load-balancer-controller -n kube-system
kubectl rollout status deployment aws-load-balancer-controller -n kube-system
kubectl delete validatingwebhookconfiguration ingress.k8s.aws/v1beta1
kubectl delete namespace my-jenkins
helm install jenkins-helm-chat ./jenkins-helm-chat --create-namespace -n my-jenkins 
kubectl delete pod -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
# Check webhook name first
kubectl get validatingwebhookconfigurations | grep aws
# Delete it (controller will recreate it)
kubectl delete validatingwebhookconfiguration ingress.k8s.aws/v1beta1
# Add the EKS chart repo
helm repo add eks https://aws.github.io/eks-charts

# Install the controller
helm install aws-load-balancer-controller eks/aws-load-balancer-controller   -n kube-system   --set clusterName=<YOUR_CLUSTER_NAME>   --set serviceAccount.create=false   --set serviceAccount.name=aws-load-balancer-controller
helm install aws-load-balancer-controller eks/aws-load-balancer-controller   -n kube-system   --set clusterName=kubernets   --set serviceAccount.create=false   --set serviceAccount.name=aws-load-balancer-controller
helm install jenkins-helm-chat ./jenkins-helm-chat --create-namespace -n my-jenkins 
kubectl delete validatingwebhookconfiguration ingress.k8s.aws/v1beta1
kubectl delete pod -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller
kubectl delete namespace my-jenkins
helm delete jenkins-helm-chat jenkin
helm delete jenkins-helm-chat jenkins-helm-chat
helm install jenkins-helm-chat ./jenkins-helm-chat --create-namespace -n my-jenkins 
helm delete jenkins-helm-chat jenkins-helm-chat
kubectl delete namespace jenkins
kubectl delete namespace my-jenkins
kubectl delete validatingwebhookconfiguration ingress-nginx-admission
kubectl get endpoints ingress-nginx-controller-admission -n ingress-nginx
helm install jenkins-helm-chat ./jenkins-helm-chat --create-namespace -n my-jenkins 
kubectl delete validatingwebhookconfiguration ingress-nginx-admission
kubectl get pods -n ingress-nginx
kubectl get svc -n ingress-nginx
kubectl delete svc -n ingress-nginx
kubectl delete svc --all -n ingress-nginx
kubectl get svc -n ingress-nginx
L
ls
kubectl delete namespace my-jenkins
kubectl delete svc --all -n ingress-nginx
helm delete jenkins-helm-chat jenkins-helm-chat
helm delete jenkins-helm-chat 
helm uninstall jenkins-helm-chat 
L
helm ls A
helm ls -A
ls
kubectl apply -f ingress-deploy.yaml 
kubectl get svc -n ingress-nginx
kubectl get svc 
kubectl apply -f ingress-deploy.yaml -n ingress-nginx
kubectl get svc 
kubectl get svc -n ingress-nginx
kubectl get svc 
kubectl get svc -n ingress-nginx
helm install jenkins-helm-chat ./jenkins-helm-chat --create-namespace -n my-jenkins 
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
helm install ingress-nginx ingress-nginx/ingress-nginx   --namespace ingress-nginx   --create-namespace
kubectl get svc -n ingress-nginx
kubectl get endpoints ingress-nginx-controller-admission -n ingress-nginx
kubectl get pods -n ingress-nginx
kubectl delete pods -n ingress-nginx

kubectl get svc -n ingress-nginx
kubectl apply -f ingress-deploy.yaml -n ingress-nginx
kubectl delete validatingwebhookconfiguration ingress-nginx-admission
kubectl rollout restart deployment ingress-nginx-controller -n ingress-nginx
kubectl rollout status deployment ingress-nginx-controller -n ingress-nginx
kubectl get pods
kubectl delete pods -n ingress-nginx
kubectl delete pods -all -n ingress-nginx
kubectl delete pods --all -n ingress-nginx
kubectl get pods
kubectl delete pods --all -n ingress-nginx
kubectl get pods
kubectl delete namespace -n ingress-nginx
kubectl get svc
kubectl get svc -n ingress-deploy.yaml 
kubectl get svc -n ingress-nges
kubectl get namespace
kubectl delete namespace ingress-nginx
kubectl get svc -n ingress-nges
kubectl get pods
kubectl delete namespace -n ingress-nginx
kubectl delete pods --all -n ingress-nginx
kubectl get pods
kubectl delete pods --all -n ingress-nginx
kubectl get pods
kubectl describe nginx-deploy-86c57bc6b8-72kx9
kubectl get pods
kubectl get nginx-deploy-86c57bc6b8-r2pjn
kubectl delete  nginx-deploy-86c57bc6b8-r2pjn
kubectl delete nginx-deploy-86c57bc6b8-r2pjn
kubectl get pods
kubectl svc pods
kubectl get svc 
kubectl get svc -n ingress-nginx
kubectl delete pods --all -n ingress-nginx
kubectl get svc 
kubectl get pods -n ingress-nginx
kubectl 
kubectl get pods
kubectl get pods -n ingress-nginx
kubectl delete validatingwebhookconfiguration ingress-nginx-admission
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
helm install ingress-nginx ingress-nginx/ingress-nginx   --namespace ingress-nginx   --create-namespace
kubectl get pods -n ingress-nginx
kubectl get svc -n ingress-nginx
helm install ingress-nginx ingress-nginx/ingress-nginx   --namespace ingress-nginx   --create-namespace
kubectl get namespace
kubectl delete  namespace my-jenkins
helm delete ingress-nginx ingress-nginx/ingress-nginx   
helm install ingress-nginx ingress-nginx/ingress-nginx   --namespace ingress-nginx   --create-namespace
helm list -n ingress-nginx
helm delete ingress-nginx
helm delete ingress-nginx-4.15.0
helm uninstall ingress-nginx -n ingress-nginx
helm install ingress-nginx ingress-nginx/ingress-nginx   --namespace ingress-nginx   --create-namespace
helm uninstall ingress-nginx -n ingress-nginx
kubectl delete validatingwebhookconfiguration ingress-nginx-admission
elm install ingress-nginx ingress-nginx/ingress-nginx   --namespace ingress-nginx   --create-namespace
helm install ingress-nginx ingress-nginx/ingress-nginx   --namespace ingress-nginx   --create-namespace
kubectl wait --namespace ingress-nginx   --for=condition=ready pod   --selector=app.kubernetes.io/component=controller   --timeout=120s
kubectl get svc -n ingress-nginx
helm uninstall jenkins-helm-chat 
helm install jenkins-helm-chat ./jenkins-helm-chat/ 
root@ip-172-31-22-168:~# helm install jenkins-helm-chat ./jenkins-helm-chat/ 
Error: INSTALLATION FAILED: Internal error occurred: failed calling webhook "vingress.elbv2.k8s.aws": failed to call webhook: Post "https://aws-load-balancer-webhook-service.kube-system.svc:443/validate-networking-v1-ingress?timeout=10s": dial tcp 10.107.46.66:443: connect: connection refused
kubectl get pods -n kube-system | grep aws-load-balancer
helm repo add eks https://aws.github.io/eks-charts
helm install aws-load-balancer-controller eks/aws-load-balancer-controller   -n kube-system   --set clusterName=kubernetes   --set serviceAccount.create=false   --set serviceAccount.name=aws-load-balancer-controller
kubectl rollout restart deployment aws-load-balancer-controller -n kube-system
kubectl rollout status deployment aws-load-balancer-controller -n kube-system
ls
cat ebs-storageclass.yaml 
kubectl get svc -n ingress-nginx
kubectl rollout status deployment aws-load-balancer-controller -n kube-system
kubectl get pods
kubectl get svc -n ingress-nginx
helm install jenkins-helm-chat ./jenkins-helm-chat/ 
helm uninstall jenkins-helm-chat 
helm install jenkins-helm-chat ./jenkins-helm-chat/ 
kubectl get namespace my-jenkins -o yaml | grep -A5 finalizers
kubectl get namespaces
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
kubectl get namespace my-jenkins -o yaml | grep -A5 finalizers
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
helm uninstall jenkins-helm-chat 
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
kubectl get namespace my-jenkins -o yaml | grep -A5 finalizers
helm uninstall jenkins-helm-chat 
kubectl delete validatingwebhookconfiguration ingress.k8s.aws
kubectl get endpoints
kubectl describe svc nginx-service
kubectl get mutatingwebhookconfiguration | grep ingress-nginx
kubectl get namespace my-jenkins -o yaml | grep -A5 finalizers
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
kubectl get validatingwebhookconfigurations
kubectl delete validatingwebhookconfiguration ingress-nginx-admission
helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx   --set controller.admissionWebhooks.enabled=false
kubectl get nodes
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
helm uninstall jenkins-helm-chat 
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
helm uninstall jenkins-helm-chat 
kubectl get namespace
kubectl delete namespace my-jenkines
kubectl delete namespace my-jenkins
helm uninstall jenkins-helm-chat 
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
kubectl describe nodes | grep -A3 Taints
docker system prune -af --volumes
snap install docker  
docker system prune -af --volumes
df -h
du -sh /var/lib/docker/* 2>/dev/null | sort -rh | head -20
du -sh /var/lib/containerd/* 2>/dev/null | sort -rh | head -20
crictl rmi --prune
kubectl describe nodes | grep -A3 Taints
df -h
crictl rmi --prune
crictl rm $(crictl ps -a -q)
crictl rm $(crictl ps  -q)
crictl rm $(crictl ps)
crictl rm $(crictl ps  -q)
crictl stop $(crictl ps  -q)
crictl rm $(crictl ps  -q)
crictl stop$(crictl ps  -q)
crictl stop $(crictl ps  -q)
crictl rm $(crictl ps  -q)
df -h
docker system prune --all
sudo du -sh /var/*
crictl rmi --prune
crictl ps -a
crictl rm $(crictl ps -a -q)
sudo su -
df -h
sudo growpart /dev/nvme0n1 1
sudo resize2fs /dev/nvme0n1p1
df -h
crictl rmi --prune
apt clean
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
helm uninstall jenkins-helm-chat 
kubectl describe nodes | grep -A3 Taints
docker system prune -af --volumes
crictl rmi --prune
journalctl --vacuum-size=100M
journalctl --vacuum-time=2d
apt-get clean
apt-get autoremove -y
find / -xdev -size +100M -exec ls -lh {} \; 2>/dev/null | sort -k5 -rh | head -20
# Kubernetes auto-removes the taint once disk pressure clears
kubectl describe nodes | grep -A3 Taints
# Should show:
# Taints: <none>
kubectl taint nodes --all node.kubernetes.io/disk-pressure:NoSchedule-
# Run this on BOTH nodes
docker system prune -af --volumes
journalctl --vacuum-size=100M
apt-get clean
# Then verify
df -h
kubectl get nodes  # STATUS should be Ready, not pressure
kubectl get nodes
kubectl taint nodes --all node.kubernetes.io/disk-pressure:NoSchedule-
kubectl describe nodes | grep -A3 Taints
kubectl taint nodes --all node.kubernetes.io/disk-pressure:NoSchedule-
kubectl untaint nodes --all node.kubernetes.io/disk-pressure:NoSchedule-
# Kubernetes auto-removes the taint once disk pressure clears
kubectl describe nodes | grep -A3 Taints
# Should show:
# Taints: <none>
helm uninstall jenkins-helm-chat 
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
helm uninstall jenkins-helm-chat 
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
helm delete jenkins-helm-chat
kubectl delete namespace my-jenkins
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
kubectl delete validatingwebhookconfiguration ingress.k8s.aws
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
# Find exact name
kubectl get validatingwebhookconfigurations
# Delete the AWS one
kubectl delete validatingwebhookconfiguration <exact-name-shown>
kubectl get validatingwebhookconfigurations
kubectl delete validatingwebhookconfiguration ingress.k8s.aws
sed -i 's/ingressClassName: alb/ingressClassName: nginx/' ./jenkins-helm-chat/values
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
kubectl delete namespace my-jenkins
helm install jenkins-helm-chat ./jenkins-helm-chat/   --namespace my-jenkins   --create-namespace
helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx   --set controller.admissionWebhooks.enabled=false
kubectl delete namespace ingress-nginx
kubectl get namespace
ps -ef | grep ingress-nginx
kill -9 ingress-nginx
ps -ef | grep ingress-nginx
date
kubectl get namespace
kubectl get svc
kubectl get pods
kubectl describe nginx-deploy-86c57bc6b8-4498 
kubectl describ pode nginx-deploy-86c57bc6b8-4498 
kubectl describe pod nginx-deploy-86c57bc6b8-4498 
kubectl describe pods nginx-deploy-86c57bc6b8-4498 
kubectl get pods
kubectl describe pods nginx-deploy-86c57bc6b8-44978
kubectl delete pods nginx-deploy-86c57bc6b8-44978
kubectl get pods
kubectl delete pods nginx-deplo*
kubectl delete pods nginx-deploy-86c57bc6b8-4nc7m    
kubectl delete pods nginx-deploy-86c57bc6b8-72kx9    
kubectl delete pods nginx-deploy-86c57bc6b8-75dd2    
kubectl delete pods nginx-deploy-86c57bc6b8-7fx87    
kubectl delete pods nginx-deploy-86c57bc6b8-7hmw5    
kubectl delete pods nginx-deploy-86c57bc6b8-7x557    
kubectl delete pods nginx-deploy-86c57bc6b8-8cc5d    
kubectl delete pods nginx-deploy-86c57bc6b8-8cw9q    
kubectl delete pods nginx-deploy-86c57bc6b8-8gqnj    
kubectl delete pods nginx-deploy-86c57bc6b8-bvfht    
kubectl delete pods nginx-deploy-86c57bc6b8-dfz8j    
kubectl delete pods nginx-deploy-86c57bc6b8-dsdrg    
kubectl delete pods nginx-deploy-86c57bc6b8-fbwk5    
kubectl delete pods nginx-deploy-86c57bc6b8-fnmhs    
kubectl delete pods nginx-deploy-86c57bc6b8-h6bp9    
kubectl delete pods nginx-deploy-86c57bc6b8-jg62p    
kubectl delete pods nginx-deploy-86c57bc6b8-lfds7    
kubectl delete pods nginx-deploy-86c57bc6b8-nkt2n    
kubectl delete pods nginx-deploy-86c57bc6b8-nzh45    
kubectl delete pods nginx-deploy-86c57bc6b8-p87k8    
kubectl delete pods nginx-deploy-86c57bc6b8-pbkzx    
kubectl delete pods nginx-deploy-86c57bc6b8-pkfrp    
kubectl delete pods nginx-deploy-86c57bc6b8-prqvb    
kubectl delete pods nginx-deploy-86c57bc6b8-r2pjn    
kubectl delete pods nginx-deploy-86c57bc6b8-rvx9z    
kubectl delete pods nginx-deploy-86c57bc6b8-smbft    
kubectl delete pods nginx-deploy-86c57bc6b8-smz67    
kubectl delete pods nginx-deploy-86c57bc6b8-v2fsh    
kubectl delete pods nginx-deploy-86c57bc6b8-v8lsv    
kubectl delete pods nginx-deploy-86c57bc6b8-vxnzr    
kubectl delete pods nginx-deploy-86c57bc6b8-vznvt    
kubectl delete pods nginx-deploy-86c57bc6b8-w8l5g    
kubectl delete pods nginx-deploy-86c57bc6b8-znn8q    
kubectl delete pods nginx-deployment-96b9d695-2s74w  
kubectl delete pods nginx-deployment-96b9d695-4v7fc  
kubectl delete pods nginx-deployment-96b9d695-57pbl  
kubectl delete pods nginx-deployment-96b9d695-5kgkl  
kubectl delete pods nginx-deployment-96b9d695-5vbmv  
kubectl delete pods nginx-deployment-96b9d695-6gjpj  
kubectl delete pods nginx-deployment-96b9d695-6jqn7  
kubectl delete pods nginx-deployment-96b9d695-7bqlp  
kubectl delete pods nginx-deployment-96b9d695-7mw69  
kubectl delete pods nginx-deployment-96b9d695-bdgq9  
kubectl delete pods nginx-deployment-96b9d695-c9cxr  
kubectl delete pods nginx-deployment-96b9d695-hgk88  
kubectl delete pods nginx-deployment-96b9d695-jhbtw  
kubectl delete pods nginx-deployment-96b9d695-jhjhj  
kubectl delete pods nginx-deployment-96b9d695-m2ms9  
kubectl delete pods nginx-deployment-96b9d695-n49x5  
kubectl delete pods nginx-deployment-96b9d695-n4tvc  
kubectl delete pods nginx-deployment-96b9d695-r8pgn  
kubectl delete pods nginx-deployment-96b9d695-rsmh2  
kubectl delete pods nginx-deployment-96b9d695-s4jhb  
kubectl delete pods nginx-deployment-96b9d695-s7g8d  
kubectl delete pods nginx-deployment-96b9d695-scpdk  
kubectl delete pods nginx-deployment-96b9d695-vksrx  
kubectl get pods
ls
rm -rf ingress-deploy.yaml
kubectl get pods
kubectl delete pods nginx-deploy-86c57bc6b8-9fqlh nginx-deploy-86c57bc6b8-qjgfs nginx-deployment-96b9d695-lb9jh
kubectl get pods
kubectl get sc
kubectl get svc
kubectl get svc -n ingress-nginx
ls
vi deploy.yml
kubectl get all -n ingress-nginx
kubectl get pods -A | grep ingress-nginx
kubectl apply -f deploy.yml 
kubectl get pods -A | grep ingress-nginx
kubectl get all -n ingress-nginx
kubectl get pods -A | grep ingress-nginx
kubectl get all -n ingress-nginx
kubectl get svc -n ingress-nginx
kubectl get namspace
kubectl get namespace
kubectl delete namespace my-jenkins
kubectl get svc -n ingress-nginx
kubectl get pods -A | grep ingress-nginx
kubectl describe pod ingress-nginx-controller-5f5f4df94b-2ztms
kubectl describe pods ingress-nginx-controller-5f5f4df94b-2ztms
kubectl get pods -n ingress-nginx
kubectl describe pods ingress-nginx-controller-5f5f4df94b-2ztms
kubectl get pods -n ingress-nginx
kubectl delete pods ingress-nginx-controller-5f5f4df94b-2ztms
kubectl get pods -n ingress-nginx
helm install jenkins-helm-chat ./jenkins-helm-chat  --namespace my-jenkins --create-namespace --dry-run
helm install jenkins-helm-chat ./jenkins-helm-chat  --namespace my-jenkins --create-namespace 
kubectl delete namespace my-jenkins
helm install jenkins-helm-chat ./jenkins-helm-chat  --namespace my-jenkins --create-namespace 
kubectl delete namespace my-jenkins
kubectl delete validatingwebhookconfiguration ingress.k8s.aws
kubectl get validatingwebhookconfigurations
kubectl delete validatingwebhookconfiguration aws-load-balancer-webhook
helm install jenkins-helm-chat ./jenkins-helm-chat  --namespace my-jenkins --create-namespace 
kubectl get svc -n ingress-nginx
hel ls -A
hel ls -a
helm ls -a
helm ls -A
helm ls -n my-jenkins
kubectl get all -n  my-jenkins
kubectl get pods -n my-jenkins
ls
mkdir kube
cd kube
ls
git clone "https://github.com/kavithakavi9493/kuberenetes-all-files.git"
ls
cd kuberenetes-all-files/
ls
rm -rf README.md 
ls
cd ../
ls
git init
git remote add origin https://github.com/ManasaMarigowda/Kube.git
git branch -M main
git push -u origin main
git branch
git add .
git commit -m "Initial commit"
git push -u origin main
cd kuberenetes-all-files/
cd ../
git branch kuberenetes-all-files
git branch
git checkout kuberenetes-all-files 
git branch
cd kuberenetes-all-files/
git add .
git commit -m "Initial commit"
git push -u origin main
git push -u origin kuberenetes-all-files
git push -u origin main
ld
cd ../
git add .
git commit -m "Initial commit"
git push -u origin main
