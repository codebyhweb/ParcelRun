<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ParcelRun - @yield('title', 'Your Journey, Your Car, Your Way!')</title>
    <!-- Use Google Fonts: Plus Jakarta Sans -->
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        primary: '#FF7A00',
                        secondary: '#0B1B2B',
                        dark: '#1C1C1E',
                        light: '#F4F6F8'
                    },
                    borderRadius: {
                        'xl': '25px',
                        '2xl': '25px',
                        '3xl': '25px',
                        '4xl': '25px',
                        '5xl': '25px',
                    },
                    fontFamily: {
                        sans: ['"Plus Jakarta Sans"', 'sans-serif'],
                    }
                }
            }
        }
    </script>
    @stack('styles')
</head>

<body class="bg-light text-dark">
    <!-- Header/Navigation -->
    <nav class="absolute top-0 left-0 w-full z-50 px-6 py-6 flex justify-between items-center text-white">
        <div class="flex items-center space-x-2">
            <!-- Bolt-like logo style (just text for now) -->
            <a href="/" class="text-3xl font-bold tracking-tight text-white hover:opacity-80 transition">
                ParcelRun
            </a>
        </div>

        <div class="flex items-center space-x-6">
            <div class="hidden md:flex items-center space-x-2 font-semibold">
                <img src="https://flagcdn.com/w20/ng.png" alt="NG" class="w-5 h-auto rounded-sm">
                <span>EN</span>
            </div>
            <a href="/contact" class="hidden md:block font-semibold hover:opacity-80 transition">Support</a>
            <a href="#" class="bg-white text-black px-6 py-2.5 rounded-[15px] font-bold hover:bg-gray-100 transition shadow-lg">Login</a>
            <button id="menu-btn" class="text-white hover:opacity-80 transition cursor-pointer">
                <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"></path>
                </svg>
            </button>
        </div>
    </nav>

    @yield('content')

    <!-- Footer Section -->
    <footer class="bg-secondary pt-20 pb-10 text-white border-t border-secondary">
        <div class="container px-6 max-w-full">
            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-10 mb-16">
                <div class="lg:col-span-2">
                    <div class="flex items-center space-x-2 mb-6">
                        <span class="text-3xl font-black text-white tracking-tight">ParcelRun</span>
                    </div>
                    <p class="text-gray-400 leading-relaxed pr-10">Drive the Experience: Your Journey, Your Car, Your Way! Premium ride booking and interstate travel service across the country.</p>
                </div>

                <div>
                    <h5 class="font-bold text-white mb-6 text-lg">Pages</h5>
                    <ul class="space-y-4 text-gray-400 font-medium">
                        <li><a href="/ride" class="hover:text-primary transition">Ride Booking</a></li>
                        <li><a href="/interstate" class="hover:text-primary transition">Interstate Travel</a></li>
                        <li><a href="/about" class="hover:text-primary transition">About Us</a></li>
                        <li><a href="/drive" class="hover:text-primary transition">Drive with Us</a></li>
                    </ul>
                </div>

                <div>
                    <h5 class="font-bold text-white mb-6 text-lg">Resources</h5>
                    <ul class="space-y-4 text-gray-400 font-medium">
                        <li><a href="/why-choose-us" class="hover:text-primary transition">Why Choose Us</a></li>
                        <li><a href="/safety" class="hover:text-primary transition">Safety</a></li>
                        <li><a href="/faq" class="hover:text-primary transition">FAQ</a></li>
                        <li><a href="/contact" class="hover:text-primary transition">Contact Us</a></li>
                    </ul>
                </div>

                <div>
                    <h5 class="font-bold text-white mb-6 text-lg">Connect</h5>
                    <div class="flex space-x-4 mb-8">
                        <a href="#" class="w-10 h-10 bg-white/10 rounded-full flex items-center justify-center text-gray-300 hover:bg-primary hover:text-white transition">fb</a>
                        <a href="#" class="w-10 h-10 bg-white/10 rounded-full flex items-center justify-center text-gray-300 hover:bg-primary hover:text-white transition">tw</a>
                        <a href="#" class="w-10 h-10 bg-white/10 rounded-full flex items-center justify-center text-gray-300 hover:bg-primary hover:text-white transition">ig</a>
                    </div>
                    <h5 class="font-bold text-white mb-4 text-lg">Contact</h5>
                    <ul class="space-y-2 text-gray-400 font-medium text-sm">
                        <li>hello@parcelrun.example</li>
                        <li>+1 (555) 123-4567</li>
                    </ul>
                </div>
            </div>

            <div class="border-t border-white/10 pt-8 flex flex-col md:flex-row justify-between items-center text-sm font-medium text-gray-500">
                <p>&copy; 2026 ParcelRun. All Rights Reserved.</p>
                <div class="flex space-x-6 mt-4 md:mt-0">
                    <a href="/terms" class="hover:text-primary transition">Terms of Service</a>
                    <a href="/privacy" class="hover:text-primary transition">Privacy Policy</a>
                </div>
            </div>
        </div>
    </footer>
    <div id="sidebar-overlay" class="fixed inset-0 bg-black/60 z-[60] hidden opacity-0 transition-opacity duration-300"></div>
    <div id="sidebar" class="fixed top-0 right-0 h-full w-80 bg-secondary z-[70] transform translate-x-full transition-transform duration-300 shadow-2xl flex flex-col">
        <div class="p-6 flex justify-between items-center border-b border-white/10">
            <span class="text-2xl font-black text-white tracking-tight">ParcelRun</span>
            <button id="close-btn" class="text-gray-400 hover:text-white transition cursor-pointer">
                <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                </svg>
            </button>
        </div>
        <div class="flex-1 overflow-y-auto p-6">
            <ul class="space-y-6 text-lg font-bold text-gray-200">
                <li><a href="/" class="block hover:text-primary transition">Home</a></li>
                <li><a href="/why-choose-us" class="block hover:text-primary transition">Why Choose Us</a></li>
                <li><a href="/ride" class="block hover:text-primary transition">Ride Booking</a></li>
                <li><a href="/interstate" class="block hover:text-primary transition">Interstate Travel</a></li>
                <li><a href="/about" class="block hover:text-primary transition">About Us</a></li>
                <li><a href="/drive" class="block hover:text-primary transition">Drive with Us</a></li>
            </ul>
            <div class="mt-10 pt-10 border-t border-white/10">
                <a href="/admin/login" class="block w-full text-center bg-primary text-white px-6 py-4 rounded-[15px] font-bold hover:bg-orange-600 transition shadow-lg">Login / Register</a>
                <a href="/contact" class="block text-center mt-4 font-semibold text-gray-400 hover:text-primary transition">Support Center</a>
            </div>
        </div>
    </div>

    @stack('scripts')
    <script>
        const menuBtn = document.getElementById('menu-btn');
        const closeBtn = document.getElementById('close-btn');
        const sidebar = document.getElementById('sidebar');
        const overlay = document.getElementById('sidebar-overlay');

        function toggleMenu() {
            const isOpen = !sidebar.classList.contains('translate-x-full');
            if (isOpen) {
                sidebar.classList.add('translate-x-full');
                overlay.classList.add('opacity-0');
                setTimeout(() => overlay.classList.add('hidden'), 300);
            } else {
                overlay.classList.remove('hidden');
                setTimeout(() => {
                    overlay.classList.remove('opacity-0');
                    sidebar.classList.remove('translate-x-full');
                }, 10);
            }
        }

        menuBtn.addEventListener('click', toggleMenu);
        closeBtn.addEventListener('click', toggleMenu);
        overlay.addEventListener('click', toggleMenu);
    </script>
</body>

</html>