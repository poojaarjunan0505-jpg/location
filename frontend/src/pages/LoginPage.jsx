import { useState } from 'react';
import { Eye, EyeOff, Lock, User } from 'lucide-react';
import { API_CONFIG } from '../config/apiConfig';
import { apiLogin } from '../services/fleetStore';

export default function LoginPage({ mockMode, apiBaseUrl, onLogin }) {
  const [username, setUsername] = useState('admin');
  const [password, setPassword] = useState('admin123');
  const [showPass, setShowPass] = useState(false);
  const [remember, setRemember] = useState(true);
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    if (!username.trim() || !password) {
      setError('Please enter both username and password.');
      return;
    }
    setLoading(true);
    try {
      if (mockMode) {
        await new Promise((r) => setTimeout(r, 250));
        onLogin({ username: username.trim(), token: 'demo-token', remember });
      } else {
        const res = await apiLogin(apiBaseUrl, username.trim(), password);
        onLogin({
          username: res.user?.username || username.trim(),
          token: res.token,
          remember,
        });
      }
    } catch (err) {
      setError(err.message || 'Login failed');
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

          {error && <div className="error-banner" role="alert">{error}</div>}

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
              autoComplete="current-password"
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

          <label className="remember-row">
            <input
              type="checkbox"
              checked={remember}
              onChange={(e) => setRemember(e.target.checked)}
            />
            <span>Remember me</span>
          </label>

          <button type="submit" className="btn-primary" disabled={loading}>
            {loading ? 'Signing in...' : 'Login'}
          </button>

          <div className="demo-pill">
            {mockMode
              ? 'Demo mode active — live Bus, Lorry, Car, Van & Bike simulation'
              : `Live backend: ${apiBaseUrl}`}
          </div>
        </form>
      </div>
    </main>
  );
}
