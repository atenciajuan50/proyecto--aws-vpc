const { DynamoDBClient } = require("@aws-sdk/client-dynamodb");
const { DynamoDBDocumentClient, PutCommand } = require("@aws-sdk/lib-dynamodb");

const client = new DynamoDBClient({});
const docClient = DynamoDBDocumentClient.from(client);

exports.handler = async (event) => {
    console.log("Evento recibido en la VPC:", JSON.stringify(event));
    
    const tableName = process.env.TABLE_NAME;
    const userId = event.userId || "user_" + Date.now(); 
    
    const params = {
        TableName: tableName,
        Item: {
            UserId: userId,
            Nombre: event.nombre || "Juan Arquitecto",
            Status: "Aislado pero conectado via Endpoint",
            Fecha: new Date().toISOString()
        }
    };

    try {
        await docClient.send(new PutCommand(params));
        return {
            statusCode: 200,
            body: JSON.stringify({ message: "¡Éxito! Datos guardados en DynamoDB a través del Endpoint privado.", userId: userId })
        };
    } catch (error) {
        console.error("Error al escribir en DynamoDB:", error);
        throw error;
    }
};