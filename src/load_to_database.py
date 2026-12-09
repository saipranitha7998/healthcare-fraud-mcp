
import pandas as pd
from pathlib import Path
from sqlalchemy import create_engine, text

# 1. Locate cleaned datasets
BASE_DIR = Path(__file__).resolve().parents[1]
DATA_DIR = BASE_DIR / "data" / "processed"

# 2. Connect to local PostgreSQL
engine = create_engine(
    "postgresql+psycopg2:///healthcare_fraud_db"
    "?host=/tmp"
)

# 3. Test database connection
with engine.connect() as conn:
    result = conn.execute(
        text("SELECT current_database()")
    )
    print("Connected to:", result.scalar())

# 4. Map CSV files to database tables
datasets = {
    "providers": "providers_clean.csv",
    "beneficiaries": "beneficiaries_clean.csv",
    "inpatient_claims": "inpatient_clean.csv",
    "outpatient_claims": "outpatient_clean.csv"
}

# 5. Load datasets into PostgreSQL
with engine.begin() as conn:

    for table_name, file_name in datasets.items():

        print(f"\nLoading {table_name}...")

        df = pd.read_csv(
            DATA_DIR / file_name,
            dtype={
                col: "string"
                for col in [
                    "Provider", "BeneID", "ClaimID",
                    "ClmAdmitDiagnosisCode",
                    "DiagnosisGroupCode"
                ] + [
                    f"ClmDiagnosisCode_{i}"
                    for i in range(1, 11)
                ] + [
                    f"ClmProcedureCode_{i}"
                    for i in range(1, 7)
                ]
            }
        )

        # Standardize column names
        df.columns = df.columns.str.lower()

        # Restore date types after reading CSV
        for col in [
            "dob", "dod",
            "claimstartdt", "claimenddt",
            "admissiondt", "dischargedt"
        ]:
            if col in df.columns:
                df[col] = pd.to_datetime(df[col])

        # Load records into PostgreSQL
        df.to_sql(
            name=table_name,
            con=conn,
            if_exists="fail",
            index=False,
            chunksize=2000,
            method="multi"
        )

        # Verify inserted records
        count = conn.execute(
            text(f"SELECT COUNT(*) FROM {table_name}")
        ).scalar()

        assert count == len(df)

        print(f"{table_name}: {count:,} records loaded")

print("\nDATA INTEGRATION COMPLETED")

engine.dispose()
