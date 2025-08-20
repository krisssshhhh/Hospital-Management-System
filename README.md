# 🏥 Hospital Management System

A comprehensive web-based Hospital Management System built with Java Servlets, JSP, and MySQL. This system provides role-based access control for administrators, doctors, and patients with features for managing appointments, patient records, and doctor profiles.

## ✨ Features

### 🔐 Authentication & Authorization
- **Multi-role Access Control**: Admin, Doctor, and Patient roles
- **Secure Login System**: Session-based authentication
- **Role-based Navigation**: Different dashboards for each user type

### 👨‍⚕️ Admin Dashboard
- **Real-time Statistics**: Patient count, doctor count, appointment metrics
- **Patient Management**: Add, edit, delete patients with automatic user account creation
- **Doctor Management**: Add, edit, delete doctors with automatic user account creation
- **Appointment Oversight**: View and manage all appointments with full details
- **System Monitoring**: Real-time alerts and activity tracking

### 👨‍⚕️ Doctor Dashboard
- **Patient Management**: View assigned patients and their details
- **Appointment Schedule**: Manage personal appointment calendar
- **Status Updates**: Approve, confirm, complete, or cancel appointments
- **Real-time Updates**: Live dashboard with current patient load

### 👤 Patient Dashboard
- **Appointment Booking**: Schedule appointments with available doctors
- **Appointment History**: View past and upcoming appointments
- **Profile Management**: Update personal information
- **Real-time Status**: Track appointment status changes

### 🎨 User Interface
- **Responsive Design**: Mobile-friendly interface
- **Hospital Theme**: Professional medical color scheme
- **Interactive Elements**: Real-time updates and smooth animations
- **Accessibility**: Proper focus states and keyboard navigation

## 🛠️ Technology Stack

- **Backend**: Java Servlets, JSP (Jakarta EE)
- **Database**: MySQL 8.0+
- **Frontend**: HTML5, CSS3, JavaScript, FontAwesome
- **Build Tool**: Maven
- **Server**: Apache Tomcat 10+
- **Architecture**: MVC Pattern with DAO Layer

## 📋 Prerequisites

- Java 17 or higher
- MySQL 8.0 or higher
- Apache Tomcat 10 or higher
- Maven 3.6 or higher

## 🚀 Installation & Setup

### 1. Clone the Repository
```bash
git clone https://github.com/yourusername/hospital-management-system.git
cd hospital-management-system
```

### 2. Database Setup
```bash
# Connect to MySQL
mysql -u root -p

# Run the schema file
source db/schema_clean.sql
```

### 3. Build the Project
```bash
mvn clean install
```

### 4. Deploy to Tomcat
```bash
# Copy WAR file to Tomcat webapps directory
cp target/HospitalManagementSystem-1.0.0.war $TOMCAT_HOME/webapps/

# Start Tomcat
$TOMCAT_HOME/bin/startup.sh
```

### 5. Access the Application
- **URL**: `http://localhost:8080/HospitalManagementSystem-1.0.0/`
- **Default Admin**: `admin` / `admin`

## 🗄️ Database Schema

### Users Table
- `id`: Primary key
- `username`: Unique username for login
- `password`: Encrypted password
- `role`: User role (admin/doctor/patient)
- `created_at`: Account creation timestamp

### Doctors Table
- `id`: Primary key
- `name`: Doctor's full name
- `specialization`: Medical specialization
- `contact`: Contact information
- `created_at`: Profile creation timestamp

### Patients Table
- `id`: Primary key
- `name`: Patient's full name
- `age`: Patient's age
- `gender`: Patient's gender
- `contact`: Contact information
- `address`: Patient's address
- `created_at`: Profile creation timestamp

### Appointments Table
- `id`: Primary key
- `patient_id`: Foreign key to patients table
- `doctor_id`: Foreign key to doctors table
- `appointment_date`: Scheduled date
- `appointment_time`: Scheduled time
- `status`: Appointment status (pending/confirmed/in_progress/completed/cancelled)
- `reason`: Appointment reason
- `priority`: Priority level (normal/urgent/emergency)
- `created_at`: Booking timestamp
- `updated_at`: Last update timestamp

## 🔧 Configuration

### Database Connection
Update `src/main/java/com/hms/util/DBConnection.java` with your database credentials:

```java
private static final String URL = "jdbc:mysql://localhost:3306/hospital_db";
private static final String USERNAME = "your_username";
private static final String PASSWORD = "your_password";
```

### Tomcat Configuration
- **Port**: Default 8080 (configurable in `server.xml`)
- **Context Path**: `/HospitalManagementSystem-1.0.0/`
- **Memory**: Recommended 2GB+ heap space

## 📱 Usage

### Admin Workflow
1. **Login** with admin credentials
2. **Add Doctors**: Create doctor profiles with automatic user accounts
3. **Add Patients**: Create patient profiles with automatic user accounts
4. **Monitor System**: View real-time statistics and alerts
5. **Manage Appointments**: Oversee all appointment activities

### Doctor Workflow
1. **Login** with doctor credentials
2. **View Patients**: See assigned patient list
3. **Manage Schedule**: View and update appointment calendar
4. **Update Status**: Change appointment statuses as needed

### Patient Workflow
1. **Login** with patient credentials
2. **Book Appointments**: Schedule appointments with available doctors
3. **View History**: Check appointment status and history
4. **Update Profile**: Modify personal information

## 🔒 Security Features

- **Session Management**: Secure session handling
- **Role-based Access**: Strict permission controls
- **Input Validation**: Server-side data validation
- **SQL Injection Prevention**: Prepared statements
- **XSS Protection**: Output encoding

## 🧪 Testing

### Manual Testing
1. **Login Test**: Test all user roles
2. **CRUD Operations**: Test create, read, update, delete for all entities
3. **Appointment Flow**: Test complete appointment lifecycle
4. **Role Restrictions**: Verify access control

### Automated Testing
```bash
# Run unit tests
mvn test

# Run integration tests
mvn verify
```

## 🐛 Troubleshooting

### Common Issues
1. **Database Connection**: Verify MySQL service and credentials
2. **Tomcat Errors**: Check logs in `$TOMCAT_HOME/logs/`
3. **Build Failures**: Ensure Java 17+ and Maven 3.6+
4. **Deployment Issues**: Verify WAR file and Tomcat configuration

### Logs
- **Application Logs**: Check Tomcat console output
- **Database Logs**: MySQL error log
- **Server Logs**: Tomcat logs directory

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Developer

**Krish Kumar**
- GitHub: [@krisssshhhh](https://github.com/krisssshhhh/)
- LinkedIn: [Krish Kumar](https://www.linkedin.com/in/krish-kumar-se08/)
- Email: krish892002@gmail.com

## 🙏 Acknowledgments

- **FontAwesome** for icons
- **MySQL** for database management
- **Apache Tomcat** for application server
- **Jakarta EE** for enterprise Java framework

## 📞 Support

For support and questions:
- Create an issue on GitHub
- Contact: krish892002@gmail.com
- Project: [Hospital Management System](https://github.com/yourusername/hospital-management-system)

---

**Note**: This is a demo project created for educational and portfolio purposes. Not intended for production use without proper security audits and testing.
