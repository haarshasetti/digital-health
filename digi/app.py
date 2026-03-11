from flask import Flask, render_template, request, redirect, url_for, session, flash
from werkzeug.security import check_password_hash, generate_password_hash
from database import get_db, query_db, insert_db

app = Flask(__name__)
app.secret_key = 'super_secret_key_for_digital_health_platform'

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        email = request.form['email']
        password = request.form['password']
        
        user = query_db('SELECT * FROM users WHERE email = ?', [email], one=True)
        
        if user and check_password_hash(user['password_hash'], password):
            session['user_id'] = user['id']
            session['role'] = user['role']
            session['name'] = user['name']
            
            if user['role'] == 'patient':
                return redirect(url_for('patient_dashboard'))
            elif user['role'] == 'doctor':
                return redirect(url_for('doctor_dashboard'))
            elif user['role'] == 'admin':
                return redirect(url_for('admin_dashboard'))
        else:
            flash('Invalid email or password')
            
    return render_template('login.html')

@app.route('/logout')
def logout():
    session.clear()
    return redirect(url_for('index'))

@app.route('/patient_dashboard')
def patient_dashboard():
    if 'user_id' not in session or session['role'] != 'patient':
        return redirect(url_for('login'))
        
    user = query_db('SELECT * FROM users WHERE id = ?', [session['user_id']], one=True)
    patient_info = query_db('SELECT * FROM patients WHERE user_id = ?', [session['user_id']], one=True)
    appointments = query_db('''
        SELECT a.*, d.specialization, h.name as hospital_name, u.name as doctor_name 
        FROM appointments a
        JOIN doctors d ON a.doctor_id = d.id
        JOIN users u ON d.user_id = u.id
        JOIN hospitals h ON d.hospital_id = h.id
        WHERE a.patient_id = ?
        ORDER BY a.appointment_date, a.appointment_time
    ''', [session['user_id']])
    
    return render_template('patient_dashboard.html', user=user, patient=patient_info, appointments=appointments)

@app.route('/doctor_dashboard')
def doctor_dashboard():
    if 'user_id' not in session or session['role'] != 'doctor':
        return redirect(url_for('login'))
        
    user = query_db('SELECT * FROM users WHERE id = ?', [session['user_id']], one=True)
    doctor_info = query_db('SELECT * FROM doctors WHERE user_id = ?', [session['user_id']], one=True)
    
    # We need the actual doctor id from the doctors table, not user_id
    doc_id = doctor_info['id'] if doctor_info else None
    
    appointments = []
    if doc_id:
        appointments = query_db('''
            SELECT a.*, p.age, p.gender, u.name as patient_name, u.phone, u.profile_image 
            FROM appointments a
            JOIN patients pt ON a.patient_id = pt.user_id
            JOIN users u ON pt.user_id = u.id
            LEFT JOIN (SELECT user_id, CAST((JULIANDAY('now') - JULIANDAY(date_of_birth))/365 AS INTEGER) as age, gender FROM patients) p ON a.patient_id = p.user_id
            WHERE a.doctor_id = ?
            ORDER BY a.appointment_date, a.appointment_time
        ''', [doc_id])
        
    return render_template('doctor_dashboard.html', user=user, doctor=doctor_info, appointments=appointments)


@app.route('/admin_dashboard')
def admin_dashboard():
    if 'user_id' not in session or session['role'] != 'admin':
        return redirect(url_for('login'))
        
    stats = {
        'users': query_db('SELECT COUNT(*) as count FROM users', one=True)['count'],
        'doctors': query_db('SELECT COUNT(*) as count FROM doctors', one=True)['count'],
        'patients': query_db('SELECT COUNT(*) as count FROM patients', one=True)['count'],
        'hospitals': query_db('SELECT COUNT(*) as count FROM hospitals', one=True)['count'],
        'appointments': query_db('SELECT COUNT(*) as count FROM appointments', one=True)['count']
    }
    
    recent_users = query_db('SELECT * FROM users ORDER BY created_at DESC LIMIT 5')
    
    return render_template('admin_dashboard.html', stats=stats, recent_users=recent_users)

if __name__ == '__main__':
    app.run(debug=True)
