
## Overview

EvalEdu is a decentralized, transparent teacher evaluation system built on the Stacks blockchain using Clarity smart contracts. This system enables educational institutions to manage teacher performance evaluations in a trustless, immutable, and transparent manner.

## Features

### Core Functionality
- **Teacher Registration**: Register teachers with unique identifiers and metadata
- **Evaluator Management**: Assign authorized evaluators (administrators, department heads)
- **Performance Evaluations**: Submit detailed performance scores across multiple criteria
- **Score Aggregation**: Calculate average scores and total evaluation counts
- **Transparency**: All evaluations are permanently recorded on the blockchain
- **Access Control**: Only authorized evaluators can submit evaluations
- **Query System**: Retrieve teacher profiles, evaluation history, and statistics

### Evaluation Criteria
- Teaching Quality (0-100)
- Student Engagement (0-100)
- Course Material Quality (0-100)
- Professionalism (0-100)
- Innovation & Improvement (0-100)

## Contract Structure

### Data Structures

**Teacher Profile**
- Principal (Stacks address)
- Name
- Department
- Subject Area
- Registration Timestamp
- Total Evaluations
- Average Score

**Evaluation Record**
- Evaluation ID
- Teacher Principal
- Evaluator Principal
- Individual Scores (5 criteria)
- Overall Score
- Comments
- Timestamp
- Academic Period

### Key Functions

**Administrative**
- `initialize-system`: Set up contract owner
- `register-teacher`: Add new teacher to system
- `add-evaluator`: Authorize evaluation submission rights
- `remove-evaluator`: Revoke evaluator access

**Evaluation Management**
- `submit-evaluation`: Record new teacher evaluation
- `get-teacher-profile`: Retrieve teacher information
- `get-evaluation`: Fetch specific evaluation details
- `get-teacher-evaluations`: List all evaluations for a teacher
- `get-average-score`: Calculate teacher's average performance

**Statistics & Reporting**
- `get-total-teachers`: Count registered teachers
- `get-total-evaluations`: Count all evaluations
- `is-evaluator`: Check evaluator authorization status

## Installation

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet/getting-started)
- Node.js (for testing)

### Setup
```bash
# Clone or navigate to project
cd EvalEdu

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Usage

### Register a Teacher
```clarity
(contract-call? .teacher-evaluation register-teacher 
  'ST1TEACHER123 
  "Dr. Jane Smith" 
  "Computer Science" 
  "Data Structures")
```

### Add an Evaluator
```clarity
(contract-call? .teacher-evaluation add-evaluator 'ST1EVALUATOR456)
```

### Submit an Evaluation
```clarity
(contract-call? .teacher-evaluation submit-evaluation 
  'ST1TEACHER123 
  u85  ;; teaching-quality
  u90  ;; student-engagement
  u88  ;; course-material
  u92  ;; professionalism
  u87  ;; innovation
  "Excellent performance this semester" 
  "Fall 2024")
```

### Query Teacher Performance
```clarity
(contract-call? .teacher-evaluation get-average-score 'ST1TEACHER123)
```

## Benefits

### For Institutions
- **Transparency**: Immutable records prevent data manipulation
- **Accountability**: Clear evaluation trail for all stakeholders
- **Analytics**: Easy access to performance trends
- **Cost Reduction**: No centralized database infrastructure

### For Teachers
- **Fairness**: Transparent criteria and evaluation process
- **Historical Record**: Complete performance history
- **Credibility**: Blockchain-verified credentials

### For Students
- **Informed Decisions**: Access to teacher performance data
- **Quality Assurance**: Confidence in evaluation integrity

## Security Considerations

- Only contract owner can register teachers and add evaluators
- Only authorized evaluators can submit evaluations
- All data is immutable once recorded
- Principal-based authentication ensures identity verification

## Project Structure

```
EvalEdu/
├── contracts/
│   └── teacher-evaluation.clar
├── tests/
│   └── teacher-evaluation.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── Clarinet.toml
├── package.json
└── README.md
```

## Development

### Testing
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy --testnet
```

## License

MIT License

## Contributing

Contributions are welcome! Please submit pull requests or open issues for improvements.

## Contact

For questions or support, please open an issue in the repository.
