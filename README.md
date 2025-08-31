# Open Search sink connector

# English

[[Leer en español]](#Español)

This project uses the [opensearch-connector-for-apache-kafka](https://github.com/Aiven-Open/opensearch-connector-for-apache-kafka) to send data from a Kafka topic to an OpenSearch index.

## Environment

The [docker-compose.yaml](docker-compose.yaml) file defines the containers relevant for the tests:

- Kafka: local port `29092`
- Connect: local port `8083`
- AKHQ: local port `8000`
- OpenSearch: local port `9200`

### Jars

For the Kafka Connect container, the [./plugins/](./plugins/) directory is mounted as a volume. This directory contains the JARs required to run the tests:

- Kafka connector [opensearch-connector-for-apache-kafka](https://github.com/Aiven-Open/opensearch-connector-for-apache-kafka) developed by Aiven
- [smt-date-field-router](https://github.com/lautaropastorino/smt-date-field-router), used to route records to a destination index based on a date field
- Required classes to interact with AWS Glue Schema Registry

### .env file

To run the test in [./avro_router_connector](./avro_router_connector/), it is necessary to create a .env file at the root of the project and include the following AWS connection variables:

```bash
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_SESSION_TOKEN=
AWS_REGION=
```

You can obtain the values for these variables by running the following AWS CLI command:

```bash
aws configure export-credentials --profile {profile_name}
```

## Test Cases

### Plain JSON connector

In this test, JSON-formatted data is produced into a Kafka topic, and the connector replicates it into an OpenSearch index. The index must be created externally, prior to the test.

The [./plain_json_connector](./plain_json_connector/) directory contains the scripts required to run the test.
Run it with:

```bash
./plain_json_connector/run_example.sh
```

### Plain JSON Router connector

In this test, JSON-formatted data is produced into a Kafka topic, and the connector replicates it into an OpenSearch index determined by the date field of each record.
The index must be created externally, prior to the test.

To determine the destination index for each record, the SMT [smt-date-field-router](https://github.com/lautaropastorino/smt-date-field-router) is used.

The [./plain_json_router_connector](./plain_json_router_connector/) directory contains the scripts required to run the test.
Run it with:

```bash
./plain_json_router_connector/run_example.sh
```

### Avro Router connector

In this test, Avro-formatted data is produced into a Kafka topic, and the connector replicates it into an OpenSearch index determined by the date field of each record.

In this case, the index is created by the connector itself. Before the data is ingested, the test creates an OpenSearch index template that assigns an alias and defines the data types for the index fields.

The Kafka record `key` is used as the document `_id` in OpenSearch.
The insertion type is `upsert`, meaning that if two events with the same key are received, the document with that `_id` in OpenSearch will be updated.

The SMT [smt-date-field-router](https://github.com/lautaropastorino/smt-date-field-router) is used to determine the destination index for each record.

Additionally, the connector applies the [ReplaceField](https://docs.confluent.io/kafka-connectors/transforms/current/replacefield-ak.html#examples) SMT to drop fields that are not required in OpenSearch.

This test requires connectivity with AWS Glue Schema Registry, so the `.env` file must be completed with the appropriate credentials.

The [./avro_router_connector](./avro_router_connector/) directory contains the scripts required to run the test.
Run it with:

```bash
./avro_router_connector/run_example.sh
```

# Español

[[Read in English]](#English)

En este proyecto se utiliza el conector [opensearch-connector-for-apache-kafka](https://github.com/Aiven-Open/opensearch-connector-for-apache-kafka) para enviar datos desde un tópico de Kafka a un índice de Open Search.

## Entorno

El archivo [docker-compose.yaml](docker-compose.yaml) define los contenedores relevantes para las pruebas:

- Kafka: puerto local `29092`
- Connect: puerto local `8083`
- AKHQ: puerto local `8000`
- Open Search: puerto local `9200`

### Jars

Para el contenedor de Kafka Connect se mapea como volumen el directorio [./plugins/](./plugins/) que contiene los JARs necesarios para ejecutar las pruebas. Estos JARs son:

- Conector de Kafka [opensearch-connector-for-apache-kafka](https://github.com/Aiven-Open/opensearch-connector-for-apache-kafka) desarrollado por Aiven
- [smt-date-field-router](https://github.com/lautaropastorino/smt-date-field-router) para mapear el índice destino según la fecha del registro
- Clases necesarias para interactuar con el Glue Schema Registry de AWS

### Archivo .env

Para ejecutar la prueba de [./avro_router_connector](./avro_router_connector/) es necesario crear el archivo `.env` del root del proyecto y colocar las siguientes variables de conexión a AWS:

```bash
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_SESSION_TOKEN=
AWS_REGION=
```
Para conocer los valores de dichos campos es posible ejecutar el siguiente comando de la CLI de AWS:

```bash
aws configure export-credentials --profile {nombre_del_perfil}
```

## Casos

### Plain JSON connector

En esta prueba se carga información en formato JSON al tópico y el conector la replica en un índice de Open Search. La creación del índice es externa al conector.

En el directorio [./plain_json_connector](./plain_json_connector/) se encuentran los scripts necesarios para ejecutar la prueba. Ejecutar mediante el script [run_example.sh](./plain_json_connector/run_example.sh):

```bash
./plain_json_connector/run_example.sh
```

### Plain JSON Router connector

En esta prueba se carga información en formato JSON al tópico y el conector la replica en un índice de Open Search determinado por la fecha de cada registro. La creación del índice es externa al conector.

Para determinar el índice destino de cada registro se utiliza el SMT [smt-date-field-router](https://github.com/lautaropastorino/smt-date-field-router).

En el directorio [./plain_json_router_connector](./plain_json_router_connector/) se encuentran los scripts necesarios para ejecutar la prueba. Ejecutar mediante el script [run_example.sh](./plain_json_router_connector/run_example.sh):

```bash
./plain_json_router_connector/run_example.sh
```

### AVRO Router connector

En esta prueba se carga información en formato AVRO al tópico y el conector la replica en un índice de Open Search determinado por la fecha de cada registro. 

La creación del índice es realizada por el propio conector. Antes de la ejecución de la carga de datos la prueba se encarga de crear un _index-template_ en Open Search que asigna un alias y los tipos de datos de los campos que tendrá el índice.

Se utiliza como `_id` del documento en Open Search la `key` del evento de Kafka. El tipo de inserción en Open Search es `upsert`, por lo tanto, al recibir dos eventos con la misma `key`, el documento con ese `_id_` en Open Search será actualizado.

Para determinar el índice destino de cada registro se utiliza el SMT [smt-date-field-router](https://github.com/lautaropastorino/smt-date-field-router).

El conector utiliza el SMT [ReplaceField](https://docs.confluent.io/kafka-connectors/transforms/current/replacefield-ak.html#examples) para descartar algunos campos que no son requeridos en Open Search.

La prueba requiere conexión con el servicio Glue Schema Registry de AWS por lo que es necesario completar el archivo `.env` con las credenciales de acceso.

En el directorio [./avro_router_connector](./avro_router_connector/) se encuentran los scripts necesarios para ejecutar la prueba. Ejecutar mediante el script [run_example.sh](./avro_router_connector/run_example.sh):

```bash
./avro_router_connector/run_example.sh
```