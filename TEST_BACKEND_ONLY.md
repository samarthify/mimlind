# Testing Backend Without Mobile App

You can test the backend API while setting up Flutter. Here's how:

## Step 1: Start MongoDB

**Option A: Local MongoDB**
```powershell
mongod
```

**Option B: MongoDB Atlas (Cloud - No installation needed)**
1. Go to https://www.mongodb.com/cloud/atlas
2. Create free account
3. Create a cluster
4. Get connection string
5. Update `backend/.env`:
   ```
   MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/community-resources
   ```

## Step 2: Start Backend Server

```powershell
cd backend
npm install    # First time only
npm start
```

You should see:
```
Server running in development mode on port 5000
MongoDB Connected: ...
```

## Step 3: Test API Endpoints

### Using Browser

1. **Health Check:**
   ```
   http://localhost:5000/api/health
   ```
   Should return: `{"status":"OK","message":"Server is running"}`

### Using PowerShell (curl)

**Register a User:**
```powershell
$body = @{
    email = "test@example.com"
    password = "password123"
    role = "donor"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/auth/register" -Method Post -Body $body -ContentType "application/json"
```

**Login:**
```powershell
$body = @{
    email = "test@example.com"
    password = "password123"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:5000/api/auth/login" -Method Post -Body $body -ContentType "application/json"
$token = $response.token
Write-Host "Token: $token"
```

**Get Resources (Public):**
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/api/resources" -Method Get
```

**Create Resource (Protected - Need Token):**
```powershell
$headers = @{
    "Authorization" = "Bearer YOUR_TOKEN_HERE"
    "Content-Type" = "application/json"
}

$body = @{
    title = "Test Resource"
    description = "This is a test resource"
    category = "food"
    coordinates = @(0, 0)  # [longitude, latitude]
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/resources" -Method Post -Body $body -Headers $headers
```

### Using Postman

1. Download Postman: https://www.postman.com/downloads/

2. **Register User:**
   - Method: POST
   - URL: `http://localhost:5000/api/auth/register`
   - Body (raw JSON):
     ```json
     {
       "email": "test@example.com",
       "password": "password123",
       "role": "donor"
     }
     ```

3. **Login:**
   - Method: POST
   - URL: `http://localhost:5000/api/auth/login`
   - Body (raw JSON):
     ```json
     {
       "email": "test@example.com",
       "password": "password123"
     }
     ```
   - Copy the `token` from response

4. **Create Resource:**
   - Method: POST
   - URL: `http://localhost:5000/api/resources`
   - Headers:
     - `Authorization: Bearer YOUR_TOKEN_HERE`
     - `Content-Type: application/json`
   - Body (raw JSON):
     ```json
     {
       "title": "Fresh Vegetables",
       "description": "Assorted fresh vegetables",
       "category": "food",
       "coordinates": [-122.4194, 37.7749],
       "address": "123 Main St, San Francisco"
     }
     ```

5. **Get All Resources:**
   - Method: GET
   - URL: `http://localhost:5000/api/resources`

## Available Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user
- `GET /api/auth/me` - Get current user (requires token)

### Resources
- `GET /api/resources` - List all resources
- `GET /api/resources?category=food` - Filter by category
- `GET /api/resources?latitude=37.7749&longitude=-122.4194&radius=10` - Filter by location
- `GET /api/resources/:id` - Get single resource
- `POST /api/resources` - Create resource (requires token, donor only)
- `PUT /api/resources/:id` - Update resource (requires token, owner only)
- `DELETE /api/resources/:id` - Delete resource (requires token, owner only)
- `PUT /api/resources/:id/claim` - Claim resource (requires token, recipient only)

### Users
- `GET /api/users/profile` - Get profile (requires token)
- `PUT /api/users/profile` - Update profile (requires token)
- `POST /api/users/location` - Update location (requires token)

## Next Steps

Once Flutter is installed (see `INSTALL_FLUTTER.md`), you can:
1. Connect the mobile app to this backend
2. Test the full user experience
3. Use real GPS location instead of test coordinates

