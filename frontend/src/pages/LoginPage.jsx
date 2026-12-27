import { useState } from 'react';
import { Eye, EyeOff, Lock, Phone, User } from 'lucide-react';
import { API_CONFIG } from '../config/apiConfig';
import { apiLogin, apiRegister } from '../services/fleetStore';

export default function LoginPage({ apiBaseUrl, onLogin }) {
  const [isRegister, setIsRegister] = useState(false);
  const [username, setUsername] = useState('');
  const [fullName, setFullName] = useState('');
  const [phone, setPhone] = useState('');
  const [password, setPassword] = useState('');
  const [showPass, setShowPass] = useState(false);
  const [remember, setRemember] = useState(true);
  const [error, setError] = useState('');
  const [info, setInfo] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setInfo('');

    if (!username.trim() || !password) {
      setError('Please enter both username and password.');
      return;
    }

    setLoading(true);
    try {
      if (isRegister) {
        const cleanPhone = phone.trim();
        const digitsOnly = cleanPhone.replace(/\D/g, '');
        if (!fullName.trim()) {
          setError('Please enter your full name.');
          setLoading(false);
          return;
        }
        if (!cleanPhone) {
          setError('Please enter your phone number.');
          setLoading(false);
          return;
        }
        if (digitsOnly.length < 10 || digitsOnly.length > 15) {
          setError('Please enter a valid phone number (10 to 15 digits).');
          setLoading(false);
          return;
        }
        await apiRegister(apiBaseUrl, {
          username: username.trim(),
          password,
          full_name: fullName.trim(),
          phone: cleanPhone,
        });
        setInfo('Account created! Sign in with your username and password.');
        setIsRegister(false);
        return;
      }

      const res = await apiLogin(apiBaseUrl, username.trim(), password);
      onLogin({
        username: res.user?.username || username.trim(),
        fullName: res.user?.full_name || username.trim(),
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
                  placeholder="Full Name"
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
              placeholder="Username"
              autoComplete="username"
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
              placeholder="Password"
              autoComplete={isRegister ? 'new-password' : 'current-password'}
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

          <div className="demo-pill">API: {apiBaseUrl}</div>
        </form>
      </div>
    </main>
  );
}
