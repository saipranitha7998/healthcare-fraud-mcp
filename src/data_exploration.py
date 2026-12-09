
import pandas as pd
from pathlib import Path

# Dataset directory
DATA_DIR = Path(__file__).resolve().parents[1] / "data" / "raw"

# Load training datasets
providers = pd.read_csv(DATA_DIR / "Train.csv")

beneficiaries = pd.read_csv(
    DATA_DIR / "Train_Beneficiarydata.csv"
)

inpatient = pd.read_csv(
    DATA_DIR / "Train_Inpatientdata.csv"
)

outpatient = pd.read_csv(
    DATA_DIR / "Train_Outpatientdata.csv"
)

# Display dataset dimensions
print("HEALTHCARE DATASET SUMMARY")
print("=" * 50)

print("Providers:", providers.shape)
print("Beneficiaries:", beneficiaries.shape)
print("Inpatient Claims:", inpatient.shape)
print("Outpatient Claims:", outpatient.shape)

# Total claims
total_claims = len(inpatient) + len(outpatient)

print("Total Claims:", total_claims)

# Provider fraud distribution
print("\nPOTENTIAL FRAUD DISTRIBUTION")
print(providers["PotentialFraud"].value_counts())

# Fraud percentage
fraud_rate = (
    providers["PotentialFraud"].eq("Yes").mean() * 100
)

print(f"\nPotential Fraud Rate: {fraud_rate:.2f}%")

# STEP 4.6 - Column-level analysis

datasets = {
    "Providers": providers,
    "Beneficiaries": beneficiaries,
    "Inpatient": inpatient,
    "Outpatient": outpatient
}

for name, df in datasets.items():

    print("\n" + "=" * 60)
    print(f"{name.upper()} DATASET")
    print("=" * 60)

    print("\nCOLUMN DETAILS")

    column_summary = pd.DataFrame({
        "Data_Type": df.dtypes,
        "Missing_Count": df.isnull().sum(),
        "Missing_Percentage": (
            df.isnull().mean() * 100
        ).round(2),
        "Unique_Values": df.nunique()
    })

    print(column_summary.to_string())

    print("\nDuplicate Rows:", df.duplicated().sum())

