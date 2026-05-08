function scrollToBooking() {
    document.getElementById('booking-section').scrollIntoView({
        behavior: 'smooth'
    });
}

// Add simple scroll animation support
document.addEventListener('DOMContentLoaded', () => {
    const observer = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                entry.target.classList.add('fade-in');
            }
        });
    }, {
        threshold: 0.1
    });

    const elementsToAnimate = document.querySelectorAll('.booking-container');
    elementsToAnimate.forEach(el => observer.observe(el));
});
