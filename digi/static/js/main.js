// main.js - Interactive frontend logic
document.addEventListener('DOMContentLoaded', () => {
    // Add smooth animations to elements
    const fadeElements = document.querySelectorAll('.fade-in');
    
    // Auto hide flash messages
    const flashes = document.querySelectorAll('.flash-messages .alert');
    if (flashes.length > 0) {
        setTimeout(() => {
            flashes.forEach(flash => {
                flash.style.opacity = '0';
                flash.style.transform = 'translateY(-10px)';
                flash.style.transition = 'all 0.5s ease';
                setTimeout(() => flash.remove(), 500);
            });
        }, 5000);
    }
});
