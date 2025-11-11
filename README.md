# Farm2Plate Authentication Service

A secure user authentication service built with Node.js, Express, PostgreSQL, and JWT.

## Features

- User registration with secure password hashing (bcrypt)
- User login with JWT token generation
- Protected profile route with JWT authentication
- Input validation using express-validator
- Duplicate username/email prevention
- Dockerized application with PostgreSQL
- Modern, responsive HTML web interface
- Raw SQL queries with PostgreSQL (pg library)

## Tech Stack

- **Node.js** with Express
- **PostgreSQL** database (using `pg` library)
- **express-validator** for validation
- **JWT** for session management
- **bcrypt** for password hashing
- **Docker** for containerization

## Prerequisites

- Docker and Docker Compose installed
- Node.js 20+ (for local development)

## Quick Start

### Using Docker (Recommended)

1. Make scripts executable:
   ```bash
   chmod +x start.sh stop.sh
   ```

2. Start the service:
   ```bash
   ./start.sh
   ```

   Wait for the containers to start and migrations to run. The service will be available at `http://localhost:3000`

3. Stop the service:
   ```bash
   ./stop.sh
   ```

4. If you need to run migrations manually:
   ```bash
   docker-compose exec app npm run migrate
   ```

### Manual Setup

1. Install dependencies:
   ```bash
   npm install
   ```

2. Set up environment variables:
   ```bash
   cp env.template .env
   # Edit .env with your database credentials
   ```

3. Set up the database:
   - Make sure PostgreSQL is running
   - Create the database: `createdb ftp_auth`
   - Run migrations: `npm run migrate`

4. Start the server:
   ```bash
   npm start
   ```

## API Endpoints

### Health Check
- **GET** `/health` - Check if the service is running

### Authentication

#### Register
- **POST** `/api/auth/register`
  - Body:
    ```json
    {
      "username": "johndoe",
      "email": "john@example.com",
      "password": "password123"
    }
    ```
  - Response:
    ```json
    {
      "message": "User registered successfully",
      "user": {
        "id": "uuid",
        "username": "johndoe",
        "email": "john@example.com",
        "createdAt": "2024-01-01T00:00:00.000Z"
      }
    }
    ```

#### Login
- **POST** `/api/auth/login`
  - Body (with username):
    ```json
    {
      "username": "johndoe",
      "password": "password123"
    }
    ```
  - Body (with email):
    ```json
    {
      "email": "john@example.com",
      "password": "password123"
    }
    ```
  - Response:
    ```json
    {
      "message": "Login successful",
      "token": "jwt-token-here",
      "user": {
        "id": "uuid",
        "username": "johndoe",
        "email": "john@example.com"
      }
    }
    ```

### Protected Routes

#### Get Profile
- **GET** `/api/profile`
  - Headers:
    ```
    Authorization: Bearer <jwt-token>
    ```
  - Response:
    ```json
    {
      "message": "Profile retrieved successfully",
      "user": {
        "id": "uuid",
        "username": "johndoe",
        "email": "john@example.com",
        "createdAt": "2024-01-01T00:00:00.000Z",
        "updatedAt": "2024-01-01T00:00:00.000Z"
      }
    }
    ```

## Environment Variables

- `DATABASE_URL` - PostgreSQL connection string
- `JWT_SECRET` - Secret key for JWT token signing
- `JWT_EXPIRES_IN` - Token expiration time (default: 24h)
- `PORT` - Server port (default: 3000)
- `NODE_ENV` - Environment (development/production)

## Project Structure

```
.
├── src/
│   ├── server.js              # Express server setup
│   ├── database/
│   │   ├── connection.js      # PostgreSQL connection pool
│   │   ├── migrate.js         # Database migration script
│   │   └── sql/
│   │       └── users.js       # User-related SQL queries
│   ├── routes/
│   │   ├── auth.js            # Authentication routes
│   │   └── profile.js         # Profile routes
│   ├── middleware/
│   │   └── auth.js            # JWT authentication middleware
│   └── validators/
│       └── authValidators.js  # Express-validator rules
├── public/                    # Static HTML files
│   ├── index.html
│   ├── login.html
│   ├── register.html
│   ├── profile.html
│   └── styles.css
├── Dockerfile                 # Docker image configuration
├── docker-compose.yml         # Docker Compose configuration
├── start.sh                   # Start script
├── stop.sh                    # Stop script
├── env.template               # Environment variables template
└── package.json               # Dependencies
```

## Security Features

- Passwords are hashed using bcrypt (10 salt rounds)
- JWT tokens for stateless authentication
- Input validation with express-validator
- Duplicate username/email prevention
- Password never returned in API responses
- SQL injection protection via parameterized queries

## Database Schema

The application uses a single `users` table with the following structure:

```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  username VARCHAR(50) UNIQUE NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## Testing the API

### Testing with cURL (Terminal)

#### 1. Health Check
```bash
curl http://localhost:3000/health
```

#### 2. Register a User
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","email":"test@example.com","password":"password123"}'
```

#### 3. Login with Username
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"password123"}'
```

#### 4. Login with Email
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'
```

#### 5. Get Profile (Protected Route)
First, get the token from login:
```bash
TOKEN=$(curl -s -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"password123"}' | grep -o '"token":"[^"]*"' | cut -d'"' -f4)
```

Then use the token to access profile:
```bash
curl -X GET http://localhost:3000/api/profile \
  -H "Authorization: Bearer $TOKEN"
```

### Testing with Browser (Web Interface)

1. **Open the web interface:**
   - Open your browser and navigate to: `http://localhost:3000`
   - You'll see the home page with navigation links

2. **Register a new user:**
   - Click on "Create Account" or go to: `http://localhost:3000/register.html`
   - Fill in the form:
     - Username: (minimum 3 characters, alphanumeric and underscores only)
     - Email: (valid email address)
     - Password: (minimum 6 characters)
   - Click "Register"
   - On success, you'll be redirected to the login page

3. **Login:**
   - Click on "Login" or go to: `http://localhost:3000/login.html`
   - Enter your username (or email) and password
   - Click "Login"
   - On success, you'll be redirected to the profile page and your token will be stored in browser's localStorage

4. **View Profile:**
   - Click on "View Profile" or go to: `http://localhost:3000/profile.html`
   - Your profile information will be displayed
   - If not logged in, you'll see an error message with a link to login

5. **Logout:**
   - On the profile page, click the "Logout" button
   - This will clear your token and redirect you to the login page

## Development

- View logs: `docker-compose logs -f`
- Run migrations: `docker-compose exec app npm run migrate`
- Access database: `docker-compose exec postgres psql -U ftp_user -d ftp_auth`

## License

ISC
