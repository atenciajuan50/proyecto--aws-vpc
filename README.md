# AWS Secure Serverless Architecture: Private VPC, Lambda y DynamoDB

Este proyecto demuestra el despliegue de una arquitectura serverless segura y altamente aislada en AWS utilizando **Terraform** como herramienta de Infraestructura como Codigo (IaC). 

El objetivo principal es garantizar que una funcion Lambda procese datos y los almacene en una base de datos NoSQL sin exponer ningun componente a la red publica (Internet).

---

## Arquitectura del Sistema

La infraestructura consta de los siguientes componentes clave:

*   **VPC (Virtual Private Cloud):** Configurada con subredes publicas y privadas en la region `eu-west-1`.
*   **AWS Lambda (JuanVpcLambda):** Desplegada dentro de la **subred privada**. No tiene asignada ninguna IP publica, lo que impide que sea accedida desde el exterior de forma directa.
*   **Amazon DynamoDB (JuanTablaUsuarios):** Base de datos NoSQL administrada que almacena la informacion de los usuarios.
*   **VPC Gateway Endpoint (DynamoDB):** Permite que la funcion Lambda privada se comunique con DynamoDB de forma directa, interna y segura a cada paso, **sin necesidad de una NAT Gateway o transitar por el internet publico**.
*   **Roles y Politicas IAM:** Implementacion del principio de minimo privilegio para otorgar a la Lambda unicamente permisos de escritura en la tabla de DynamoDB.

---

## Requisitos Previos y Herramientas

*   **Terraform** (v1.x o superior)
*   **AWS CLI** configurado con credenciales activas
*   **Python** (para empaquetar el codigo de la funcion Lambda)

---

## Despliegue de la Infraestructura

Para replicar esta infraestructura en tu propia cuenta de AWS, sigue estos pasos:

1. **Clonar el repositorio:**
   ```bash
   git clone <URL_DE_TU_REPOSITORIO>
   cd <CARPETA_DEL_PROYECTO>