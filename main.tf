provider "aws" {
  region = "eu-west-1" # Irlanda (puedes cambiarla por eu-west-3 si prefieres París)
}

# Red aislada (VPC)
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = { Name = "juan-vpc-proyecto" }
}

# Subnet Privada
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "eu-west-1a"
  tags                 = { Name = "juan-subnet-privada" }
}

# Tabla de rutas para la subnet privada
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "juan-rt-privada" }
}

resource "aws_route_table_association" "private_assoc" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private_rt.id
}

# El Endpoint para conectar la red privada con DynamoDB gratis sin internet
resource "aws_vpc_endpoint" "dynamodb" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.eu-west-1.dynamodb"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private_rt.id]
  tags                 = { Name = "juan-endpoint-ddb" }
}

# Base de datos DynamoDB
resource "aws_dynamodb_table" "users" {
  name         = "JuanTablaUsuarios"
  billing_mode = "PAY_PER_REQUEST" # Pagas solo por lo que usas, ideal para practicar
  hash_key     = "UserId"

  attribute {
    name = "UserId"
    type = "S"
  }
}

# Grupo de Seguridad para la Lambda (Solo salida permitida)
resource "aws_security_group" "lambda_sg" {
  name        = "juan-lambda-sg"
  description = "Seguridad Lambda en VPC"
  vpc_id      = aws_vpc.main.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Rol de IAM para la Lambda
resource "aws_iam_role" "lambda_role" {
  name = "juan-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

# Permiso para que la Lambda cree interfaces de red dentro de la VPC
resource "aws_iam_role_policy_attachment" "lambda_vpc_access" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# Permiso a medida para escribir en la tabla DynamoDB
resource "aws_iam_policy" "lambda_dynamo_policy" {
  name = "juan-lambda-dynamo-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["dynamodb:PutItem", "dynamodb:UpdateItem"]
      Resource = aws_dynamodb_table.users.arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_dynamo_attach" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_dynamo_policy.arn
}

# Creación de la función Lambda en AWS
resource "aws_lambda_function" "my_lambda" {
  filename      = "lambda_function.zip" # Este zip se creará automáticamente en el paso de comandos
  function_name = "JuanVpcLambda"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "nodejs18.x"

  vpc_config {
    subnet_ids         = [aws_subnet.private.id]
    security_group_ids = [aws_security_group.lambda_sg.id]
  }

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.users.name
    }
  }
}