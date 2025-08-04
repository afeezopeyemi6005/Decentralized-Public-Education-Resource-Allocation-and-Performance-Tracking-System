# Decentralized Public Education Resource Allocation and Performance Tracking System

A blockchain-based system for transparent and efficient management of public education resources, built on the Stacks blockchain using Clarity smart contracts.

## Overview

This system provides a comprehensive solution for managing public education through five interconnected smart contracts:

1. **Student Funding Contract** - Allocates funding based on student enrollment and individual needs
2. **Teacher Performance Contract** - Manages fair and transparent teacher evaluations
3. **School Resource Contract** - Tracks budget spending and resource allocation
4. **Student Achievement Contract** - Monitors student progress and school performance
5. **Parent Involvement Contract** - Encourages and tracks parent participation

## Key Features

### Transparency
- All funding allocations are recorded on-chain
- Teacher evaluations are transparent and auditable
- Resource spending is publicly trackable
- Student achievement data is immutable

### Fairness
- Funding based on actual student needs
- Standardized teacher evaluation criteria
- Equal resource allocation opportunities
- Merit-based performance tracking

### Efficiency
- Automated funding calculations
- Streamlined evaluation processes
- Real-time resource tracking
- Instant performance updates

## Contract Architecture

### Student Funding Contract (\`student-funding.clar\`)
- Manages per-student funding allocations
- Handles special needs adjustments
- Tracks enrollment changes
- Calculates total school funding

### Teacher Performance Contract (\`teacher-performance.clar\`)
- Records teacher evaluations
- Manages performance metrics
- Tracks professional development
- Handles performance-based incentives

### School Resource Contract (\`school-resource.clar\`)
- Monitors budget allocations
- Tracks spending by category
- Manages resource requests
- Ensures compliance with spending rules

### Student Achievement Contract (\`student-achievement.clar\`)
- Records test scores and grades
- Tracks student progress over time
- Calculates school performance metrics
- Manages achievement milestones

### Parent Involvement Contract (\`parent-involvement.clar\`)
- Tracks parent participation in activities
- Records volunteer hours
- Manages parent-teacher conferences
- Incentivizes community engagement

## Data Types

### Students
- Student ID (unique identifier)
- Grade level
- Special needs status
- Enrollment date
- Current school

### Teachers
- Teacher ID (unique identifier)
- Subject areas
- Years of experience
- Certification status
- Current school assignment

### Schools
- School ID (unique identifier)
- District
- Grade levels served
- Total enrollment capacity
- Current enrollment

### Funding
- Base per-student amount
- Special needs multipliers
- Performance bonuses
- Resource allocations

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation

1. Clone the repository
2. Install dependencies:
   \`\`\`bash
   npm install
   \`\`\`

3. Run tests:
   \`\`\`bash
   npm test
   \`\`\`

4. Deploy contracts:
   \`\`\`bash
   clarinet deploy
   \`\`\`

## Testing

The system includes comprehensive tests using Vitest:

- Unit tests for each contract function
- Integration tests for cross-contract interactions
- Edge case testing for error conditions
- Performance testing for large datasets

Run tests with:
\`\`\`bash
npm test
\`\`\`

## Usage Examples

### Enrolling a Student
\`\`\`clarity
(contract-call? .student-funding enroll-student u1001 u5 false)
\`\`\`

### Recording Teacher Evaluation
\`\`\`clarity
(contract-call? .teacher-performance evaluate-teacher u2001 u85 "Excellent classroom management")
\`\`\`

### Tracking Resource Spending
\`\`\`clarity
(contract-call? .school-resource record-spending u3001 "textbooks" u5000)
\`\`\`

### Recording Student Achievement
\`\`\`clarity
(contract-call? .student-achievement record-test-score u1001 "math" u92)
\`\`\`

### Logging Parent Involvement
\`\`\`clarity
(contract-call? .parent-involvement log-participation u4001 "volunteer" u4)
\`\`\`

## Security Considerations

- Only authorized administrators can modify critical data
- All transactions are logged and auditable
- Input validation prevents malicious data entry
- Access controls ensure data privacy where needed

## Future Enhancements

- Integration with existing school information systems
- Mobile app for parents and teachers
- Advanced analytics and reporting
- Multi-district support
- Automated compliance checking

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
