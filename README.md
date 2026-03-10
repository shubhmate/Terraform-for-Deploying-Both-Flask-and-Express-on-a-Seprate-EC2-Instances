# Terraform Script for Deploying Flask and Express on Separate EC2 Instances
The Terraform script performs the following tasks:
1. Creates two EC2 instances, one for the Flask backend and another for the Express frontend
2. Configures security groups to allow inbound traffic on ports 5000 (Flask) and 3000 (Express)
3. Uses user data scripts to install necessary dependencies and set up both applications on their respective EC2 instances 
4. Nginx is set up on the Express frontend instance to reverse proxy requests to the Flask backend instance, allowing both applications to be accessed through the same public IP address on different ports. 
## Prerequisites
- AWS Account
- AWS CLI installed and configured
- Terraform installed
## Usage
1. Clone the repository containing the Terraform script.
2. Navigate to the directory containing the Terraform script.
3. Initialize Terraform:
```bash
terraform init
```
4. Review the Terraform plan:
```bash
terraform plan
```
5. Apply the Terraform configuration:
```bash
terraform apply
```
6. Follow the prompts to confirm the deployment.
## Post-Deployment
After the deployment is complete, you can access the Flask application and the Express application using the public IP addresses of their respective EC2 instances. The Flask application will be available on port 5000, and the Express application will be available on port 3000.
- Flask Application: `http://<FLASK_EC2_PUBLIC_IP>:5000`
- Express Application: `http://<EXPRESS_EC2_PUBLIC_IP>:3000`
## Cleanup
To clean up the resources created by this Terraform script, run the following command:
```bash
terraform destroy
```
## Notes
- Ensure that the security group rules are properly configured to allow traffic on the specified ports.
- The user data scripts included in the Terraform configuration will install the required dependencies and set up both applications automatically. Make sure to customize the user data scripts if your applications have specific requirements.
- Always review the Terraform plan before applying to ensure that the changes align with your expectations.
## Conclusion
This Terraform script provides a streamlined way to deploy a Flask application and an Express application on separate EC2 instances, allowing for better isolation and scalability. By following the steps outlined above, you can quickly set up your environment and get your applications running in the cloud.


