-- Create source tables in Athena (reads CSV from S3 landing zone)

CREATE EXTERNAL TABLE dea_p02_vehicle_matching.src_dvla (
    vrm STRING,
    vin STRING,
    make STRING,
    model STRING,
    engine_cc INT,
    fuel_type STRING,
    body_type STRING,
    colour STRING,
    manufacture_year INT,
    registration_date STRING,
    doors INT
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION 's3://YOUR-BUCKET/landing/dvla/'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE dea_p02_vehicle_matching.src_smmt (
    smmt_id STRING,
    make STRING,
    model_variant STRING,
    exact_cc INT,
    bhp INT,
    fuel_type STRING,
    body_type STRING,
    gearbox_type STRING,
    doors INT,
    registration_date STRING,
    vin_prefix STRING
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION 's3://YOUR-BUCKET/landing/smmt/'
TBLPROPERTIES ('skip.header.line.count'='1');

CREATE EXTERNAL TABLE dea_p02_vehicle_matching.src_thatcham (
    abi_code STRING,
    make STRING,
    model_name STRING,
    abi_description STRING,
    insurance_group INT,
    cc INT,
    bhp INT,
    fuel_type STRING,
    body_style STRING,
    transmission STRING,
    doors INT,
    start_date STRING,
    end_date STRING,
    kerb_weight INT,
    co2_emissions INT
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION 's3://YOUR-BUCKET/landing/thatcham/'
TBLPROPERTIES ('skip.header.line.count'='1');
