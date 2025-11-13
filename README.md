# Veterinary Client Communication Preference Tracking

A blockchain-based practice management platform for documenting client contact preferences, automating appointment reminders, and optimizing client engagement in veterinary practices.

## Overview

This smart contract system enables veterinary practices to track and manage client communication preferences, automate reminder systems, and maintain detailed records of client interactions. Built on the Stacks blockchain using Clarity, it provides a transparent, immutable, and secure way to manage client communications while ensuring compliance with client preferences.

## Features

### Client Management
- **Profile Registration**: Register clients with comprehensive contact information
- **Preference Tracking**: Document preferred communication channels (email, SMS, phone, mail)
- **Consent Management**: Track opt-in/opt-out status for different communication types
- **Contact History**: Maintain complete communication logs

### Appointment Reminders
- **Automated Scheduling**: Set up reminder schedules for appointments
- **Multi-Channel Delivery**: Support for various communication channels
- **Customizable Timing**: Configure reminder intervals (24h, 48h, 1 week, etc.)
- **Delivery Tracking**: Monitor reminder delivery status and confirmations

### Health Updates
- **Vaccination Reminders**: Automated notifications for upcoming vaccinations
- **Wellness Check Reminders**: Regular health checkup notifications
- **Treatment Follow-ups**: Post-treatment care reminders
- **Custom Health Alerts**: Practice-specific health notifications

### Engagement Optimization
- **Response Tracking**: Monitor client response rates to communications
- **Preference Analytics**: Track most effective communication channels
- **Engagement Scoring**: Calculate client engagement levels
- **No-Show Prevention**: Identify and target clients with missed appointments

### Practice Benefits
- **Reduced No-Shows**: Automated reminders decrease missed appointments
- **Improved Compliance**: Better adherence to vaccination and treatment schedules
- **Enhanced Communication**: Respect client preferences for better relationships
- **Operational Efficiency**: Automated communications save staff time
- **Data-Driven Decisions**: Analytics for optimizing communication strategies

## Contract Architecture

### client-communication-manager
The core contract managing all client communication preferences and interactions:

- **Client Registration**: Store client profiles with contact preferences
- **Preference Management**: Update and track communication channel preferences
- **Reminder Scheduling**: Create and manage automated reminder systems
- **Communication Logging**: Track all outbound communications
- **Engagement Metrics**: Calculate and store engagement statistics
- **Consent Tracking**: Manage opt-in/opt-out preferences
- **Response Recording**: Log client responses to communications

## Data Structures

### Client Profile
- Client ID
- Contact Information (email, phone, address)
- Preferred Communication Channels
- Communication Frequency Preferences
- Opt-in/Opt-out Status
- Language Preference
- Best Contact Times

### Communication Record
- Communication ID
- Client ID
- Communication Type (reminder, health update, general)
- Channel Used (email, SMS, phone, mail)
- Timestamp
- Status (sent, delivered, read, responded)
- Content Reference

### Reminder Schedule
- Reminder ID
- Client ID
- Pet ID
- Reminder Type (appointment, vaccination, wellness)
- Schedule Pattern
- Next Due Date
- Active Status

## Key Functions

### Client Management
- `register-client`: Add new client with communication preferences
- `update-preferences`: Modify client communication preferences
- `set-opt-in-status`: Update consent for communication types
- `get-client-profile`: Retrieve complete client information

### Communication Operations
- `schedule-reminder`: Create automated reminder
- `send-communication`: Log outbound communication
- `record-response`: Track client responses
- `cancel-reminder`: Deactivate scheduled reminders

### Analytics
- `calculate-engagement-score`: Compute client engagement level
- `get-response-rate`: Calculate response rates by channel
- `identify-at-risk-clients`: Find clients with declining engagement
- `get-communication-stats`: Retrieve practice-wide statistics

### Administrative
- `update-practice-settings`: Configure practice-level preferences
- `set-default-reminders`: Configure standard reminder schedules
- `manage-permissions`: Control access to client data

## Usage Example

```clarity
;; Register a new client
(contract-call? .client-communication-manager register-client
    {
        name: "John Smith",
        email: "john@email.com",
        phone: "+1234567890",
        preferred-channel: "email",
        opt-in-reminders: true,
        opt-in-health-updates: true
    })

;; Schedule appointment reminder
(contract-call? .client-communication-manager schedule-reminder
    client-id
    "appointment"
    u24 ;; 24 hours before
    "email")

;; Record communication sent
(contract-call? .client-communication-manager send-communication
    client-id
    "appointment-reminder"
    "email"
    block-height)

;; Update client preferences
(contract-call? .client-communication-manager update-preferences
    client-id
    {
        preferred-channel: "sms",
        frequency: "weekly"
    })
```

## Benefits

### For Veterinary Practices
- **Increased Appointment Attendance**: Reduce no-shows by 30-50%
- **Better Client Retention**: Improved communication strengthens relationships
- **Time Savings**: Automation frees staff for patient care
- **Compliance Tracking**: Document all communications for records
- **Revenue Protection**: Fewer missed appointments mean better revenue

### For Pet Owners
- **Convenient Reminders**: Never miss important appointments or vaccinations
- **Preferred Communication**: Receive messages through preferred channels
- **Privacy Respect**: Control what communications they receive
- **Better Pet Care**: Timely reminders improve pet health outcomes
- **Flexibility**: Easily update preferences as needs change

### For Pets
- **Improved Healthcare**: Timely vaccinations and checkups
- **Preventive Care**: Regular wellness reminders
- **Treatment Adherence**: Follow-up reminders ensure complete care
- **Early Detection**: Regular checkups catch issues early

## Security Features

- **Access Control**: Only authorized practice staff can access client data
- **Consent Verification**: All communications respect client opt-in status
- **Audit Trail**: Complete history of all communications and changes
- **Data Privacy**: Client information protected on blockchain
- **Permission Management**: Granular control over data access

## Compliance

- **TCPA Compliance**: Respects communication consent requirements
- **Privacy Regulations**: Maintains client privacy preferences
- **Record Keeping**: Complete audit trail for regulatory compliance
- **Opt-out Management**: Easy opt-out process for clients
- **Data Retention**: Configurable retention policies

## Technical Requirements

- **Blockchain**: Stacks blockchain
- **Language**: Clarity smart contract language
- **Framework**: Clarinet for development and testing
- **Node**: Stacks node for deployment

## Getting Started

1. Clone the repository
2. Install Clarinet
3. Run tests: `clarinet test`
4. Deploy to testnet: `clarinet deploy --testnet`
5. Integrate with practice management system

## Future Enhancements

- Integration with popular veterinary practice management software
- AI-powered optimal contact time prediction
- Multi-language support for diverse client bases
- Advanced analytics dashboards
- Mobile app for clients to manage preferences
- Two-way communication capabilities
- Automated satisfaction surveys
- Loyalty program integration

## License

MIT License

## Support

For technical support or questions about implementation, please open an issue in the repository.

## Contributing

Contributions are welcome! Please submit pull requests with improvements or new features.

---

Built with ❤️ for better veterinary practice management and pet healthcare
