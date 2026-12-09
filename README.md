# HealthGuard AI

### Healthcare Provider Fraud Detection using Machine Learning and Model Context Protocol (MCP)

## Project Overview

HealthGuard AI is an end-to-end healthcare fraud risk analytics and predictive modeling project designed to identify potentially fraudulent provider behavior through healthcare claims analysis, machine learning and AI-powered investigation capabilities.

The project integrates PostgreSQL, advanced SQL analytics, predictive modeling, REST APIs and custom MCP servers to support intelligent healthcare fraud investigation.

## Business Objectives

- Identify potentially fraudulent healthcare provider behavior.
- Detect abnormal billing and reimbursement patterns.
- Analyze inpatient and outpatient healthcare claims.
- Develop provider-level fraud risk indicators.
- Support explainable, data-driven fraud investigations.
- Enable natural language interaction with healthcare analytics through MCP.

## Dataset Overview

| Dataset | Records |
|---|---:|
| Healthcare Providers | 5,410 |
| Beneficiaries | 138,556 |
| Inpatient Claims | 40,474 |
| Outpatient Claims | 517,737 |
| Total Claims | 558,211 |
| Total Database Records | 702,177 |

## System Architecture

```text
Healthcare Dataset
        |
Data Engineering & ETL
        |
PostgreSQL Database
        |
SQL Analytics & Feature Engineering
        |
Machine Learning Model
        |
FastAPI Prediction Service
        |
FastMCP Server
        |
Claude Desktop / AI Assistant
```

## Technology Stack

| Category | Technologies |
|---|---|
| Programming | Python, SQL |
| Data Engineering | Pandas, NumPy |
| Database | PostgreSQL, SQLAlchemy |
| Machine Learning | Scikit-learn, XGBoost |
| Explainable AI | SHAP |
| Backend Development | FastAPI, Pydantic |
| AI Integration | MCP, FastMCP, Claude Desktop |
| Visualization | Streamlit |
| Testing | Pytest, MCP Inspector |
| Version Control | Git, GitHub |
| Development Environment | VS Code |

## Key Capabilities

### Data Engineering

- Healthcare dataset ingestion and preprocessing
- Relational database architecture
- Primary and foreign key constraints
- Database indexing
- Data quality and integrity validation

### Fraud Analytics

- Provider-level financial analysis
- Abnormal reimbursement detection
- Potential duplicate claim identification
- Physician and beneficiary utilization analysis
- Clinical coding pattern analysis
- Statistical fraud risk indicators

### Predictive Modeling

- Provider-level feature engineering
- Class imbalance handling
- Data leakage prevention
- Baseline and advanced model comparison
- Cross-validation and performance evaluation
- Risk threshold optimization
- Model explainability and versioning

### Model Context Protocol Integration

- Custom healthcare MCP server
- Parameterized analytical tools
- Prediction API integration
- MCP resources and reusable prompts
- Structured responses and input validation
- Natural language fraud risk investigation
- Claude Desktop integration

## Planned MCP Tools

| Tool | Functionality |
|---|---|
| `get_provider_profile` | Retrieve provider information |
| `get_provider_claims` | Retrieve healthcare claims |
| `get_provider_statistics` | Analyze provider statistics |
| `detect_duplicate_claims` | Identify potential duplicate claims |
| `detect_abnormal_billing` | Analyze unusual billing behavior |
| `analyze_physician_patterns` | Analyze physician utilization |
| `analyze_beneficiary_patterns` | Analyze beneficiary utilization |
| `predict_provider_fraud` | Retrieve model-estimated fraud risk |
| `explain_fraud_prediction` | Explain model predictions |
| `get_high_risk_providers` | Prioritize investigation candidates |
| `get_model_metrics` | Retrieve model evaluation metrics |
| `generate_fraud_report` | Generate investigation reports |

## Project Structure

```text
healthcare-fraud-mcp/
├── data/
├── database/
├── src/
│   ├── data_cleaning.py
│   ├── data_exploration.py
│   └── load_to_database.py
├── models/
├── mcp_server/
├── dashboard/
├── notebooks/
├── reports/
├── tests/
├── .gitignore
└── README.md
```

## Security and Responsible AI

- Database credential protection
- Parameterized SQL queries
- Input validation
- Data access restrictions
- Secure logging and error handling
- Human oversight of fraud risk assessments

Model predictions represent potential fraud risk indicators and do not establish proof of fraudulent activity.

## Development Status

Active development. The data engineering pipeline, PostgreSQL integration and initial database integrity validation have been implemented. Advanced analytics, predictive modeling and MCP integration are under development.

## Disclaimer

This project is intended for educational, research and portfolio purposes. Raw healthcare datasets, credentials and sensitive information are excluded from version control. The application is not a production-certified healthcare fraud detection system.