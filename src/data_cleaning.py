
import pandas as pd
from pathlib import Path

# Define dataset locations
BASE_DIR = Path(__file__).resolve().parents[1]

RAW_DIR = BASE_DIR / "data" / "raw"
PROCESSED_DIR = BASE_DIR / "data" / "processed"

PROCESSED_DIR.mkdir(parents=True, exist_ok=True)

# 1. Load datasets as original source records
providers = pd.read_csv(RAW_DIR / "Train.csv")

beneficiaries = pd.read_csv(
    RAW_DIR / "Train_Beneficiarydata.csv"
)

inpatient = pd.read_csv(
    RAW_DIR / "Train_Inpatientdata.csv",
    dtype="string"
)

outpatient = pd.read_csv(
    RAW_DIR / "Train_Outpatientdata.csv",
    dtype="string"
)

# 2. Convert provider fraud labels
providers["Fraud_Label"] = providers[
    "PotentialFraud"
].map({"Yes": 1, "No": 0})

# 3. Convert beneficiary dates
for col in ["DOB", "DOD"]:
    beneficiaries[col] = pd.to_datetime(
        beneficiaries[col],
        errors="raise"
    )

# 4. Convert inpatient dates
for col in [
    "ClaimStartDt",
    "ClaimEndDt",
    "AdmissionDt",
    "DischargeDt"
]:
    inpatient[col] = pd.to_datetime(
        inpatient[col],
        errors="raise"
    )

# 5. Convert outpatient dates
for col in ["ClaimStartDt", "ClaimEndDt"]:
    outpatient[col] = pd.to_datetime(
        outpatient[col],
        errors="raise"
    )

# 6. Convert financial columns
for df in [inpatient, outpatient]:
    for col in [
        "InscClaimAmtReimbursed",
        "DeductibleAmtPaid"
    ]:
        df[col] = pd.to_numeric(
            df[col],
            errors="raise"
        )

# 7. Identify claim category
inpatient["ClaimType"] = "Inpatient"
outpatient["ClaimType"] = "Outpatient"

# 8. Validate unique identifiers
assert providers["Provider"].is_unique
assert beneficiaries["BeneID"].is_unique
assert inpatient["ClaimID"].is_unique
assert outpatient["ClaimID"].is_unique

assert providers["Fraud_Label"].notna().all()

# 9. Save cleaned datasets
providers.to_csv(
    PROCESSED_DIR / "providers_clean.csv",
    index=False
)

beneficiaries.to_csv(
    PROCESSED_DIR / "beneficiaries_clean.csv",
    index=False
)

inpatient.to_csv(
    PROCESSED_DIR / "inpatient_clean.csv",
    index=False
)

outpatient.to_csv(
    PROCESSED_DIR / "outpatient_clean.csv",
    index=False
)

# 10. Display summary
print("DATA CLEANING COMPLETED")
print("=" * 50)

print("Providers:", len(providers))
print("Beneficiaries:", len(beneficiaries))
print("Inpatient Claims:", len(inpatient))
print("Outpatient Claims:", len(outpatient))

print("\nFraud Label Distribution:")
print(providers["Fraud_Label"].value_counts())

print("\nDate Conversion:")
print(beneficiaries[["DOB", "DOD"]].dtypes)

print("\nFinancial Data Types:")
print(inpatient[
    ["InscClaimAmtReimbursed", "DeductibleAmtPaid"]
].dtypes)

print("\nAll cleaned datasets saved successfully.")
