import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';
import { useTranslation } from 'react-i18next';
import { Mail, Lock, User, Calendar, Loader2 } from 'lucide-react';

const Register = () => {
  const { t } = useTranslation();
  const [formData, setFormData] = useState({
    email: '',
    password: '',
    nickname: '',
    birthday: ''
  });
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const { register } = useAuth();
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      setError('');
      setLoading(true);
      await register(formData.email, formData.password, formData.nickname, formData.birthday);
      navigate('/');
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleChange = (e) => {
    setFormData(prev => ({ ...prev, [e.target.name]: e.target.value }));
  };

  return (
    <div className="flex flex-col items-center justify-center min-h-screen p-6 bg-slate-50 dark:bg-slate-900">
      <div className="w-full max-w-md p-8 glass-effect rounded-3xl">
        <h1 className="text-3xl font-bold text-center mb-8 text-slate-800 dark:text-white">加入隙语</h1>
        
        {error && (
          <div className="mb-4 p-3 bg-red-100 border border-red-400 text-red-700 rounded-xl text-sm">
            {error}
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="relative">
            <Mail className="absolute left-3 top-3.5 h-5 w-5 text-slate-400" />
            <input
              type="email"
              name="email"
              placeholder={t('auth.email')}
              className="w-full pl-10 pr-4 py-3 bg-slate-100 dark:bg-slate-700 rounded-2xl focus:outline-none focus:ring-2 focus:ring-primary/50 transition-all"
              value={formData.email}
              onChange={handleChange}
              required
            />
          </div>

          <div className="relative">
            <Lock className="absolute left-3 top-3.5 h-5 w-5 text-slate-400" />
            <input
              type="password"
              name="password"
              placeholder={t('auth.password')}
              className="w-full pl-10 pr-4 py-3 bg-slate-100 dark:bg-slate-700 rounded-2xl focus:outline-none focus:ring-2 focus:ring-primary/50 transition-all"
              value={formData.password}
              onChange={handleChange}
              required
            />
          </div>

          <div className="relative">
            <User className="absolute left-3 top-3.5 h-5 w-5 text-slate-400" />
            <input
              type="text"
              name="nickname"
              placeholder={t('auth.nickname_placeholder')}
              className="w-full pl-10 pr-4 py-3 bg-slate-100 dark:bg-slate-700 rounded-2xl focus:outline-none focus:ring-2 focus:ring-primary/50 transition-all"
              value={formData.nickname}
              onChange={handleChange}
            />
          </div>

          <div className="relative">
            <Calendar className="absolute left-3 top-3.5 h-5 w-5 text-slate-400" />
            <input
              type="date"
              name="birthday"
              placeholder={t('auth.birthday_placeholder')}
              className="w-full pl-10 pr-4 py-3 bg-slate-100 dark:bg-slate-700 rounded-2xl focus:outline-none focus:ring-2 focus:ring-primary/50 transition-all"
              value={formData.birthday}
              onChange={handleChange}
            />
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full py-4 bg-primary text-white rounded-2xl font-semibold shadow-lg shadow-primary/30 hover:bg-primary/90 active:scale-95 transition-all flex items-center justify-center mt-6"
          >
            {loading ? <Loader2 className="animate-spin mr-2" /> : t('auth.register')}
          </button>
        </form>

        <div className="mt-8 text-center">
          <Link to="/login" className="text-primary hover:underline text-sm font-medium">
            {t('auth.has_account')}
          </Link>
        </div>
      </div>
    </div>
  );
};

export default Register;
