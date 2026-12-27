import { useState } from 'react';
import { Eye, EyeOff, Lock, Phone, User } from 'lucide-react';
import { API_CONFIG, TEMP_FRONTEND_ONLY } from '../config/apiConfig';
import { apiLogin, apiRegister } from '../services/fleetStore';

const LOCAL_USERS_KEY = 'gps_track_preview_users';

function normalizePhone(raw) {
  const trimmed = String(raw || '').trim();
  const hasPlus = trimmed.startsWith('+');
  const digits = trimmed.replace(/\D/g, '');
  return (hasPlus ? '+' : '') + digits;
}

function readLocalUsers() {
  try {
    return JSON.parse(localStorage.getItem(LOCAL_USERS_KEY) || '[]');
  } catch {
    return [];
  }
}

export default function LoginPage({ apiBaseUrl, onLogin }) {
  const [isRegister, setIsRegister] = useState(false);
  const [username, setUsername] = useState(TEMP_FRONTEND_ONLY ? 'admin' : '');
  const [fullName, setFullName] = useState('');
  const [phone, setPhone] = useState('');
  const [password, setPassword] = useState(TEMP_FRONTEND_ONLY ? 'admin123' : '');
  const [showPass, setShowPass] = useState(false);
  const [remember, setRemember] = useState(true);
  const [error, setError] = useState('');
  const [info, setInfo] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setInfo('');

    const cleanUsername = username.trim();
    if (!cleanUsername || !password) {
      setError('All fields are required.');
      return;
    }

    setLoading(true);
    try {
      if (isRegister) {
        const cleanName = fullName.trim();
        const cleanPhone = normalizePhone(phone);
        const digitsOnly = cleanPhone.replace(/\D/g, '');
        if (!cleanName || cleanName.length < 2) {
          setError('Please enter your full name.');
          return;
        }
        if (!cleanPhone) {
          setError('Please enter your phone number.');
          return;
        }
        if (digitsOnly.length < 10 || digitsOnly.length > 15) {
          setError('Please enter a valid phone number (10 to 15 digits).');
          return;
        }
        if (cleanUsername.length < 3) {
          setError('Username must be at least 3 characters.');
          return;
        }
        if (password.length < 6) {
          setError('Password must be at least 6 characters.');
          return;
        }

        if (TEMP_FRONTEND_ONLY) {
          // Temporary frontend-only account storage (backend call skipped for preview)
          const users = readLocalUsers();
          if (
            cleanUsername.toLowerCase() === 'admin' ||
            users.some((u) => u.username.toLowerCase() === cleanUsername.toLowerCase())
          ) {
            setError('Username is already taken.');
            return;
          }
          if (
            cleanPhone === '+919000000000' ||
            users.some((u) => u.phone === cleanPhone)
          ) {
            setError('Phone number is already registered.');
            return;
          }
          users.push({
            username: cleanUsername,
            fullName: cleanName,
            phone: cleanPhone,
            password,
          });
          localStorage.setItem(LOCAL_USERS_KEY, JSON.stringify(users));
          setInfo('Account created! Sign in with your username and password.');
          setIsRegister(false);
          return;
        }

        await apiRegister(apiBaseUrl, {
          username: cleanUsername,
          password,
          full_name: cleanName,
          phone: cleanPhone,
        });
        setInfo('Account created! Sign in with your username and password.');
        setIsRegister(false);
        return;
      }

      if (TEMP_FRONTEND_ONLY) {
        // Temporary frontend-only login check: admin / admin123 (no backend validation)
        const isDefaultAdmin =
          cleanUsername === 'admin' && password === 'admin123';
        const localMatch = readLocalUsers().find(
          (u) => u.username === cleanUsername && u.password === password
        );
        if (!isDefaultAdmin && !localMatch) {
          setError('Invalid credentials. Use admin / admin123 to preview.');
          return;
        }
        onLogin({
          username: cleanUsername,
          fullName: localMatch?.fullName || 'Fleet Admin',
          role: isDefaultAdmin ? 'admin' : 'client',
          token: 'frontend-preview-session',
          remember,
        });
        return;
      }

      const res = await apiLogin(apiBaseUrl, cleanUsername, password);
      onLogin({
        username: res.user?.username || cleanUsername,
        fullName: res.user?.full_name || cleanUsername,
        role: res.user?.role || 'client',
        token: res.token,
        remember,
      });
    } catch (err) {
      setError(err.message || 'Unable to connect to backend API.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <main className="login-page">
      <div className="login-top-bar" />
      <div className="login-center">
        <form className="login-card" onSubmit={handleSubmit}>
          <div className="brand-circle">{API_CONFIG.appMonogram}</div>
          <h1 className="login-title">{API_CONFIG.appName}</h1>
          <p className="login-subtitle">Fleet &amp; Vehicle GPS Tracking</p>

          {error && (
            <div className="error-banner" role="alert">
              {error}
            </div>
          )}
          {info && (
            <div className="demo-pill" role="status" style={{ marginTop: 0, marginBottom: 12 }}>
              {info}
            </div>
          )}

          {isRegister && (
            <>
              <div className="input-group">
                <span className="input-icon">
                  <User size={18} />
                </span>
                <input
                  type="text"
                  className="input-field"
                  placeholder="Full Name *"
                  autoComplete="name"
                  required
                  value={fullName}
                  onChange={(e) => setFullName(e.target.value)}
                  aria-label="Full Name"
                />
              </div>
              <div className="input-group">
                <span className="input-icon">
                  <Phone size={18} />
                </span>
                <input
                  type="tel"
                  className="input-field"
                  placeholder="Phone Number *"
                  autoComplete="tel"
                  required
                  value={phone}
                  onChange={(e) => setPhone(e.target.value)}
                  aria-label="Phone Number"
                />
              </div>
            </>
          )}

          <div className="input-group">
            <span className="input-icon">
              <User size={18} />
            </span>
            <input
              type="text"
              className="input-field"
              placeholder={isRegister ? 'Username *' : 'Username'}
              autoComplete="username"
              required
              value={username}
              onChange={(e) => setUsername(e.target.value)}
              aria-label="Username"
            />
          </div>

          <div className="input-group">
            <span className="input-icon">
              <Lock size={18} />
            </span>
            <input
              type={showPass ? 'text' : 'password'}
              className="input-field"
              placeholder={isRegister ? 'Password * (min 6 chars)' : 'Password'}
              autoComplete={isRegister ? 'new-password' : 'current-password'}
              required
              minLength={isRegister ? 6 : undefined}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              aria-label="Password"
            />
            <button
              type="button"
              className="input-toggle"
              aria-label={showPass ? 'Hide password' : 'Show password'}
              onClick={() => setShowPass((v) => !v)}
            >
              {showPass ? <EyeOff size={18} /> : <Eye size={18} />}
            </button>
          </div>

          {!isRegister && (
            <label className="remember-row">
              <input
                type="checkbox"
                checked={remember}
                onChange={(e) => setRemember(e.target.checked)}
              />
              <span>Remember me</span>
            </label>
          )}

          <button type="submit" className="btn-primary" disabled={loading}>
            {loading
              ? isRegister
                ? 'Creating account...'
                : 'Signing in...'
              : isRegister
                ? 'Create Account'
                : 'Login'}
          </button>

          <button
            type="button"
            className="btn-outline"
            style={{ width: '100%', marginTop: 10 }}
            onClick={() => {
              setIsRegister((v) => !v);
              setError('');
              setInfo('');
            }}
          >
            {isRegister ? 'Back to Login' : 'Create New Account'}
          </button>

          <div className="demo-pill">
            {TEMP_FRONTEND_ONLY
              ? 'Customer Preview — Login: admin / admin123'
              : `API: ${apiBaseUrl}`}
          </div>
        </form>
      </div>
    </main>
  );
}
