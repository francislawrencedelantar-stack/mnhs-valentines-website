import { useState } from 'react'
import {
  Heart, Mail, CalendarDays, ShieldCheck, BookOpen, Bell, Menu, X,
  ArrowRight, Sparkles, Users, Crown, LockKeyhole, ChevronDown
} from 'lucide-react'
import { isSupabaseConfigured } from './supabaseClient'

type Page = 'home' | 'login' | 'student' | 'admin' | 'about' | 'rules'

const features = [
  { icon: BookOpen, title: 'Announcements', text: 'Official event updates and reminders from the MNHS SSLG.' },
  { icon: CalendarDays, title: 'School Activities', text: 'View approved activities, schedules, and participation details.' },
  { icon: Bell, title: 'Notifications', text: 'A planned space for important event notices and updates.' },
]

function App() {
  const [page, setPage] = useState<Page>('home')
  const [menuOpen, setMenuOpen] = useState(false)
  const [showPassword, setShowPassword] = useState(false)

  const go = (next: Page) => {
    setPage(next)
    setMenuOpen(false)
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  return (
    <div className="app-shell">
      <div className="topline">MALIM NATIONAL HIGH SCHOOL <span>•</span> BATCH 2026–2027</div>
      <header className="site-header">
        <button className="brand" onClick={() => go('home')} aria-label="Go to home">
          <span className="brand-mark"><Heart fill="currentColor" size={22}/></span>
          <span><strong>MNHS</strong><small>VALENTINE'S DAY 2027</small></span>
        </button>
        <button className="mobile-menu" onClick={() => setMenuOpen(!menuOpen)} aria-label="Toggle navigation">
          {menuOpen ? <X/> : <Menu/>}
        </button>
        <nav className={menuOpen ? 'nav open' : 'nav'}>
          <button onClick={() => go('home')}>Home</button>
          <button onClick={() => go('about')}>About</button>
          <button onClick={() => go('rules')}>Guidelines</button>
          <button className="nav-login" onClick={() => go('login')}>Student Login <ArrowRight size={16}/></button>
        </nav>
      </header>

      {page === 'home' && <main>
        <section className="hero">
          <div className="hero-glow glow-one"/><div className="hero-glow glow-two"/>
          <div className="hero-content">
            <div className="eyebrow"><Sparkles size={15}/> A SCHOOL CELEBRATION OF KINDNESS & CONNECTION</div>
            <p className="hero-school">MALIM NATIONAL HIGH SCHOOL</p>
            <h1>Valentine's <em>Day</em><span className="hero-heart">♡</span></h1>
            <div className="batch">BATCH 2026–2027</div>
            <p className="hero-copy">Celebrate friendship, kindness, and meaningful moments<br className="desktop-break"/> with the MNHS community.</p>
            <div className="hero-actions">
              <button className="primary-btn" onClick={() => go('login')}>Student Portal <ArrowRight size={17}/></button>
              <button className="secondary-btn" onClick={() => go('about')}>Discover the Event</button>
            </div>
            <div className="hero-credit">Organized by the MNHS Supreme Secondary Learner Government</div>
          </div>
          <div className="floating-card card-left"><span>♡</span><small>Share</small><strong>Kindness</strong></div>
          <div className="floating-card card-right"><span>✉</span><small>Make</small><strong>Memories</strong></div>
          <div className="hero-orbit orbit-a"/><div className="hero-orbit orbit-b"/>
        </section>

        <section className="intro section-wrap">
          <div className="section-kicker">A LITTLE ABOUT THE EVENT</div>
          <h2>Love • Connect • <em>Celebrate</em></h2>
          <p className="section-lead">A school event built around respect, friendship, kindness, and voluntary participation.</p>
          <div className="feature-grid">
            {features.map(({icon: Icon, title, text}) => <article className="feature-card" key={title}>
              <div className="feature-icon"><Icon size={22}/></div><h3>{title}</h3><p>{text}</p>
            </article>)}
          </div>
        </section>

        <section className="membership">
          <div className="section-wrap">
            <div className="section-kicker light">ACCOUNT INFORMATION</div>
            <h2>Choose your event access</h2>
            <p className="section-lead light-lead">Account details and availability will be confirmed by authorized SSLG officers.</p>
            <div className="plans">
              <article className="plan">
                <div className="plan-label"><Users size={18}/> STANDARD</div>
                <div className="price">₱5</div>
                <p>Basic event access</p>
                <ul><li>Official announcements</li><li>Approved school activities</li><li>Event information and schedules</li></ul>
              </article>
              <article className="plan vip">
                <div className="plan-label"><Crown size={18}/> VIP</div>
                <div className="price">₱10</div>
                <p>Additional approved event features</p>
                <ul><li>All Standard information</li><li>Approved VIP activities</li><li>Photo booth participation, subject to consent</li></ul>
                <div className="slots">50 VIP SLOTS • 25 BOYS / 25 GIRLS</div>
              </article>
            </div>
            <p className="manual-note"><ShieldCheck size={16}/> Payments are handled manually by authorized school officers. No online payment is collected on this website.</p>
          </div>
        </section>

        <section className="cta section-wrap">
          <div className="cta-icon"><Mail size={27}/></div>
          <div><h2>Already have an account?</h2><p>Student access will open after secure account setup and school approval.</p></div>
          <button className="primary-btn" onClick={() => go('login')}>Go to Login <ArrowRight size={16}/></button>
        </section>
      </main>}

      {page === 'login' && <main className="subpage">
        <div className="login-card">
          <div className="login-symbol"><Heart fill="currentColor"/></div>
          <div className="section-kicker">MNHS STUDENT PORTAL</div>
          <h1>Student <em>Login</em></h1>
          <p className="muted">Sign-in will be enabled after the secure Account ID authentication service is completed.</p>
          <label>Account ID</label><input placeholder="Example: B-001" disabled/>
          <label>Password</label><div className="password-wrap"><input type={showPassword ? 'text' : 'password'} placeholder="Your password" disabled/><button type="button" onClick={() => setShowPassword(!showPassword)}>{showPassword ? 'Hide' : 'Show'}</button></div>
          <button className="primary-btn full" disabled>Login is not active yet</button>
          <div className="notice"><LockKeyhole size={18}/><span>Only pre-generated accounts may sign in. Public registration is not available.</span></div>
          <p className="help-text">Need help? Contact an authorized MNHS SSLG officer in person.</p>
          <button className="text-btn" onClick={() => go('home')}>← Back to homepage</button>
        </div>
      </main>}

      {page === 'about' && <main className="subpage content-page">
        <div className="section-kicker">ABOUT THE CELEBRATION</div><h1>More than a <em>Valentine</em></h1>
        <p className="section-lead">The MNHS Valentine's Day event is designed to encourage kindness, respect, school spirit, and positive participation.</p>
        <div className="info-panel"><h2>Our event values</h2><p>Respect • Consent • Kindness • Inclusion • Responsibility</p><p>Every activity is optional. Students may decline or skip any activity without penalty. School-approved activities will be supervised by authorized personnel.</p></div>
        <button className="primary-btn" onClick={() => go('home')}>Back to Home</button>
      </main>}

      {page === 'rules' && <main className="subpage content-page">
        <div className="section-kicker">STUDENT GUIDELINES</div><h1>Respect comes <em>first</em></h1>
        <div className="info-panel"><h2>Participation guidelines</h2><ul><li>Participation in activities is voluntary.</li><li>Respect every student's boundaries and privacy.</li><li>Do not share another student's personal information or photos without permission.</li><li>Follow instructions from authorized school personnel.</li><li>Report concerns to a trusted teacher or authorized SSLG officer.</li><li>Do not use the website to harass, pressure, impersonate, or embarrass anyone.</li></ul></div>
        <button className="primary-btn" onClick={() => go('home')}>Back to Home</button>
      </main>}

      {page === 'student' && <main className="subpage content-page"><h1>Student portal</h1><p>Student features are not active until authentication and role permissions have been implemented and tested.</p></main>}
      {page === 'admin' && <main className="subpage content-page"><h1>Admin portal</h1><p>Admin tools must be protected by server-side authorization before activation.</p></main>}

      <footer className="footer">
        <div className="footer-brand"><span className="brand-mark"><Heart fill="currentColor" size={19}/></span><div><strong>MALIM NATIONAL HIGH SCHOOL</strong><small>VALENTINE'S DAY • BATCH 2026–2027</small></div></div>
        <p>Organized by the MNHS Supreme Secondary Learner Government</p>
        <div className="footer-bottom"><span>© 2027 MNHS Valentine's Day Event</span><span>Made for kindness and community <Heart size={13} fill="currentColor"/></span></div>
      </footer>
      <div className={isSupabaseConfigured ? 'connection-status configured' : 'connection-status'}>
        <span/> {isSupabaseConfigured ? 'Supabase settings detected' : 'Supabase setup required'}
      </div>
    </div>
  )
}

export default App
