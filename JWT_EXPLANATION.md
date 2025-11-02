# JWT Secret Key Explanation

## 🔐 What is JWT and Why Do We Need the Secret Key?

### What is JWT?
**JWT (JSON Web Token)** is a secure way to authenticate users without storing session data on the server. Think of it like a "ticket" that proves you're logged in.

### What is the Secret Key Used For?
The **JWT_SECRET_KEY** is a cryptographic secret used to:
1. **Sign tokens** - When creating a JWT token, the secret key is used to digitally sign it
2. **Verify tokens** - When verifying a token, the secret key is used to ensure it hasn't been tampered with

**⚠️ Security Note**: If someone gets your secret key, they can create fake tokens and impersonate any user!

---

## 📍 How JWT is Used in This Repository

### 1. **User Registration** (`/api/v1/auth/register`)
- When a user registers, they get a JWT token containing their user ID
- This token is created using `JWT_SECRET_KEY`

**Code Location**: `app/api/v1/auth.py:175`
```python
token = create_access_token(str(user.id))
```

### 2. **User Login** (`/api/v1/auth/login`)
- When a user logs in with email/password, they receive a JWT token
- This token proves they successfully authenticated

**Code Location**: `app/api/v1/auth.py:223`
```python
token = create_access_token(str(user.id))
```

### 3. **Session Creation** (`/api/v1/auth/session`)
- After logging in, users create chat sessions
- Each session gets its own JWT token containing the session ID
- This token is used to access chat endpoints

**Code Location**: `app/api/v1/auth.py:248`
```python
token = create_access_token(session_id)
```

### 4. **Protected Endpoints** (All Chat Endpoints)
All these endpoints require a valid JWT token in the `Authorization` header:

- **`POST /api/v1/chatbot/chat`** - Send a chat message
- **`POST /api/v1/chatbot/chat/stream`** - Stream chat responses
- **`GET /api/v1/chatbot/messages`** - Get chat history
- **`DELETE /api/v1/chatbot/messages`** - Clear chat history
- **`PATCH /api/v1/auth/session/{session_id}/name`** - Update session name
- **`DELETE /api/v1/auth/session/{session_id}`** - Delete session
- **`GET /api/v1/auth/sessions`** - List user sessions

**How It Works**:
1. Client sends request with header: `Authorization: Bearer <JWT_TOKEN>`
2. Server calls `verify_token(token)` which uses `JWT_SECRET_KEY` to verify
3. If valid, the request proceeds; if invalid, returns 401 Unauthorized

**Code Location**: `app/api/v1/auth.py:97-137`
```python
async def get_current_session(
    credentials: HTTPAuthorizationCredentials = Depends(security),
) -> Session:
    # Verifies token using JWT_SECRET_KEY
    session_id = verify_token(token)
    # Returns session if valid
```

### 5. **Token Creation** (`app/utils/auth.py`)
- **`create_access_token()`** - Uses `JWT_SECRET_KEY` to sign tokens
  ```python
  encoded_jwt = jwt.encode(to_encode, settings.JWT_SECRET_KEY, algorithm=settings.JWT_ALGORITHM)
  ```

### 6. **Token Verification** (`app/utils/auth.py`)
- **`verify_token()`** - Uses `JWT_SECRET_KEY` to verify tokens haven't been tampered with
  ```python
  payload = jwt.decode(token, settings.JWT_SECRET_KEY, algorithms=[settings.JWT_ALGORITHM])
  ```

---

## 🔄 Complete Authentication Flow

```
1. User registers → Gets JWT token (signed with JWT_SECRET_KEY)
   ↓
2. User logs in → Gets new JWT token
   ↓
3. User creates session → Gets session-specific JWT token
   ↓
4. User makes chat request → Includes JWT token in header
   ↓
5. Server verifies token → Uses JWT_SECRET_KEY to verify it's valid
   ↓
6. If valid → Request processed
   If invalid → Returns 401 Unauthorized
```

---

## 🛡️ Security Implications

### Why a Strong Secret Key Matters:
1. **Token Forgery**: Weak keys can be guessed, allowing attackers to create fake tokens
2. **Token Tampering**: Without proper verification, tokens can be modified
3. **User Impersonation**: If someone gets your key, they can impersonate any user

### Best Practices:
- ✅ Use a **long, random** secret (at least 32 bytes)
- ✅ **Never commit** the secret to version control
- ✅ Use **different keys** for development, staging, and production
- ✅ **Rotate** the key periodically in production
- ✅ Keep the key **private** and secure

---

## 📋 Token Contents

When a JWT token is created, it contains:
```json
{
  "sub": "user_id_or_session_id",  // Subject - the user/session ID
  "exp": 1234567890,                // Expiration timestamp
  "iat": 1234567890,                 // Issued at timestamp
  "jti": "unique-token-id"           // JWT ID for tracking
}
```

All of this is **signed** with `JWT_SECRET_KEY` to prevent tampering.

---

## ✅ Generated Secret Key

Here's a secure random key generated for you:
```
UWMzP-WUbJZ2vrPxrp13PlLDYOqtM0mdo9Dl297-GoQ
```

You can add this to your `.env.development` file:
```env
JWT_SECRET_KEY=UWMzP-WUbJZ2vrPxrp13PlLDYOqtM0mdo9Dl297-GoQ
```

Or generate a new one anytime with:
```powershell
python -c "import secrets; print(secrets.token_urlsafe(32))"
```

---

## 🎯 Summary

**JWT_SECRET_KEY is required because:**
1. ✅ Used to **sign** authentication tokens (registration, login, session creation)
2. ✅ Used to **verify** tokens on protected endpoints (all chat endpoints)
3. ✅ Prevents **token forgery** and **tampering**
4. ✅ Ensures **secure authentication** without server-side session storage

**Without it:**
- ❌ Cannot create authentication tokens
- ❌ Cannot verify tokens
- ❌ All protected endpoints will fail
- ❌ Authentication system won't work


