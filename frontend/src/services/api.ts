import axios from 'axios';

const resolveApiBaseUrl = (): string => {
  const configured = import.meta.env.VITE_API_URL?.trim();
  if (!configured) {
    // Uses Vite dev proxy (/api -> backend) locally, or same-origin /api/v1 if reverse-proxied
    return '/api/v1';
  }
  const normalized = configured.replace(/\/+$/, '');
  return normalized.endsWith('/api/v1') ? normalized : `${normalized}/api/v1`;
};

const api = axios.create({
  baseURL: resolveApiBaseUrl(),
  headers: {
    'Content-Type': 'application/json',
  },
});

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  if (config.data instanceof FormData) {
    delete config.headers['Content-Type'];
  }
  return config;
});

export default api;
