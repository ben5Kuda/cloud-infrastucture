export AWS_REGION=eu-west-1

aws eks delete-nodegroup --cluster-name my-eks-cluster --nodegroup-name my-eks-cluster-node-group --region $AWS_REGION

# wait for deletion
while aws eks describe-nodegroup --cluster-name my-eks-cluster --nodegroup-name my-eks-cluster-node-group --region $AWS_REGION >/dev/null 2>&1; do
  echo "waiting for nodegroup deletion..."
  sleep 6
done
echo "nodegroup deleted (or not found)"
