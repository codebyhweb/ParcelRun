<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ParcelRun - Admin Portal</title>
    <!-- Use Google Fonts: Plus Jakarta Sans -->
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3.x.x/dist/cdn.min.js"></script>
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
                        'xl': '20px',
                        '2xl': '20px',
                        '3xl': '20px',
                        '4xl': '20px',
                        '5xl': '20px',
                    },
                    fontFamily: {
                        sans: ['"Plus Jakarta Sans"', 'sans-serif'],
                    }
                }
            }
        }
    </script>
    <style>
        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 8px;
        }

        ::-webkit-scrollbar-track {
            background: transparent;
        }

        ::-webkit-scrollbar-thumb {
            background: transparent;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: transparent;
        }

        .card {
            background-color: #ffffff;
            border-radius: 20px;
            border: 1px solid #f3f4f6;
            padding: 1.5rem;
            box-shadow: 0 1px 2px 0 rgba(0, 0, 0, 0.05);
        }

        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 15px;
            font-weight: 700;
            transition: all 0.3s ease;
            cursor: pointer;
        }

        .btn-primary {
            background-color: #ff6a00;
            color: #ffffff;
            box-shadow: 0 10px 15px -3px rgba(255, 106, 0, 0.3);
        }

        .btn-primary:hover {
            background-color: #ea580c;
            transform: translateY(-0.25rem);
        }

        .btn-outline {
            background-color: #ffffff;
            color: #0b192c;
            border: 1px solid #e5e7eb;
        }

        .btn-outline:hover {
            background-color: #f9fafb;
        }

        .bg-secondary {
            background-color: #f7f4f2ff;
        }
    </style>
    @yield('styles')
</head>

<body class="bg-light font-sans text-secondary flex min-h-screen m-0 overflow-x-hidden">

    <!-- Mobile Header -->
    <div class="lg:hidden bg-white w-full px-5 py-3 flex justify-between items-center fixed top-0 left-0 right-0 z-30 border-b border-gray-100">
        <!-- Hamburger Button -->
        <button id="mobile-menu-btn" class="w-10 h-10 bg-gray-50 rounded-[12px] flex items-center justify-center text-secondary hover:bg-gray-100 transition cursor-pointer">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"></path>
            </svg>
        </button>

        <!-- Right Side -->
        <div class="flex items-center space-x-5">
            <!-- Notification -->
            <button class="text-gray-400 hover:text-primary transition relative">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 17h5l-1.405-1.405A2.032 2.032 0 0118 14.158V11a6.002 6.002 0 00-4-5.659V5a2 2 0 10-4 0v.341C7.67 6.165 6 8.388 6 11v3.159c0 .538-.214 1.055-.595 1.436L4 17h5m6 0v1a3 3 0 11-6 0v-1m6 0H9"></path>
                </svg>
            </button>

            <div class="h-6 w-px bg-gray-100"></div>

            <!-- User Profile -->
            <div class="flex items-center cursor-pointer">
                <div class="w-10 h-10 rounded-[12px] bg-secondary text-white flex items-center justify-center font-black text-sm shadow-md">
                    {{ Auth::user() ? strtoupper(substr(Auth::user()->name, 0, 2)) : 'QI' }}
                </div>
                <svg class="w-3 h-3 text-gray-300 ml-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="3" d="M19 9l-7 7-7-7"></path>
                </svg>
            </div>
        </div>
    </div>

    <!-- Sidebar Overlay -->
    <div id="sidebar-overlay" class="fixed inset-0 bg-black/60 z-40 hidden lg:hidden transition-opacity"></div>

    <!-- Sidebar -->
    <aside id="admin-sidebar" x-data="{ activeMenu: '{{ request()->routeIs('admin.riders.*') ? 'riders' : (request()->routeIs('admin.drivers.*') ? 'drivers' : '') }}' }" class="w-[280px] bg-secondary text-white h-screen fixed -left-[280px] lg:left-0 top-0 overflow-y-auto flex flex-col z-50 shadow-2xl transition-all duration-300">
        <div class="p-3">
            <div class="text-3xl font-black text-white tracking-tight mb-10 lg:mb-12">ParcelRun<span class="text-primary text-4xl leading-none">.</span></div>

            <div class="mb-8 mt-10 lg:mt-0">
                <span class="text-[10px] font-bold text-gray-500 uppercase tracking-widest mb-4 block pl-4">Core</span>
                <a href="{{ route('admin.dashboard') }}" class="flex items-center space-x-3 px-4 py-3 rounded-[15px] font-semibold transition {{ request()->routeIs('admin.dashboard') ? 'bg-primary text-white shadow-lg shadow-orange-500/20' : 'text-gray-400 hover:text-white hover:bg-white/5' }}">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6"></path>
                    </svg>
                    <span>Dashboard</span>
                </a>
            </div>

            <div class="mb-8">
                <span class="text-[10px] font-bold text-gray-500 uppercase tracking-widest mb-4 block pl-4">Management</span>
                <!-- Riders Menu -->
                <div class="mb-1">
                    <button @click="activeMenu = activeMenu === 'riders' ? '' : 'riders'" class="w-full flex items-center justify-between px-4 py-3 rounded-[15px] font-semibold transition {{ request()->routeIs('admin.riders.*') ? 'bg-primary text-white shadow-lg shadow-orange-500/20' : 'text-gray-400 hover:text-white hover:bg-white/5' }}">
                        <div class="flex items-center space-x-3">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z"></path>
                            </svg>
                            <span>Riders</span>
                        </div>
                        <svg :class="activeMenu === 'riders' ? 'rotate-180' : ''" class="w-4 h-4 transition-transform duration-200" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path></svg>
                    </button>
                    <div x-show="activeMenu === 'riders'" x-transition class="pl-12 pr-4 py-2 space-y-3 mt-1">
                        <a href="{{ route('admin.riders.index') }}" class="block text-sm font-medium {{ request()->routeIs('admin.riders.index') && !request()->has('status') ? 'text-primary' : 'text-gray-400 hover:text-white' }}">All Riders</a>
                        <a href="{{ route('admin.riders.index', ['status' => 'active']) }}" class="block text-sm font-medium {{ request()->get('status') == 'active' ? 'text-primary' : 'text-gray-400 hover:text-white' }}">Active Riders</a>
                        <a href="{{ route('admin.riders.index', ['status' => 'suspended']) }}" class="block text-sm font-medium {{ request()->get('status') == 'suspended' ? 'text-primary' : 'text-gray-400 hover:text-white' }}">Suspended</a>
                    </div>
                </div>

                <!-- Drivers Menu -->
                <div class="mb-1">
                    <button @click="activeMenu = activeMenu === 'drivers' ? '' : 'drivers'" class="w-full flex items-center justify-between px-4 py-3 rounded-[15px] font-semibold transition {{ request()->routeIs('admin.drivers.*') ? 'bg-primary text-white shadow-lg shadow-orange-500/20' : 'text-gray-400 hover:text-white hover:bg-white/5' }}">
                        <div class="flex items-center space-x-3">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 14v3m4-3v3m4-3v3M3 21h18M3 10h18M3 7l9-4 9 4M4 10h16v11H4V10z"></path>
                            </svg>
                            <span>Drivers</span>
                        </div>
                        <svg :class="activeMenu === 'drivers' ? 'rotate-180' : ''" class="w-4 h-4 transition-transform duration-200" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path></svg>
                    </button>
                    <div x-show="activeMenu === 'drivers'" x-transition class="pl-12 pr-4 py-2 space-y-3 mt-1">
                        <a href="{{ route('admin.drivers.index') }}" class="block text-sm font-medium {{ request()->routeIs('admin.drivers.index') && !request()->has('status') ? 'text-primary' : 'text-gray-400 hover:text-white' }}">All Drivers</a>
                        <a href="{{ route('admin.drivers.index', ['status' => 'pending']) }}" class="block text-sm font-medium {{ request()->get('status') == 'pending' ? 'text-primary' : 'text-gray-400 hover:text-white' }}">Pending Verification</a>
                        <a href="{{ route('admin.drivers.index', ['status' => 'active']) }}" class="block text-sm font-medium {{ request()->get('status') == 'active' ? 'text-primary' : 'text-gray-400 hover:text-white' }}">Active Drivers</a>
                        <a href="{{ route('admin.drivers.index', ['status' => 'suspended']) }}" class="block text-sm font-medium {{ request()->get('status') == 'suspended' ? 'text-primary' : 'text-gray-400 hover:text-white' }}">Suspended</a>
                    </div>
                </div>
                <a href="{{ route('admin.otps.index') }}" class="flex items-center space-x-3 px-4 py-3 rounded-[15px] font-semibold transition mb-1 {{ request()->routeIs('admin.otps.*') ? 'bg-primary text-white shadow-lg shadow-orange-500/20' : 'text-gray-400 hover:text-white hover:bg-white/5' }}">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"></path>
                    </svg>
                    <span>OTP Requests</span>
                </a>
                <a href="{{ route('admin.otps.test-sms') }}" class="flex items-center space-x-3 px-4 py-3 rounded-[15px] font-semibold transition mb-1 {{ request()->routeIs('admin.otps.test-sms') ? 'bg-primary text-white shadow-lg shadow-orange-500/20' : 'text-gray-400 hover:text-white hover:bg-white/5' }}">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 10h.01M12 10h.01M16 10h.01M9 16H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-5l-5 5v-5z"></path>
                    </svg>
                    <span>Test SMS</span>
                </a>
                <a href="{{ route('admin.transport.index') }}" class="flex items-center space-x-3 px-4 py-3 rounded-[15px] font-semibold transition {{ request()->routeIs('admin.transport.*') ? 'bg-primary text-white shadow-lg shadow-orange-500/20' : 'text-gray-400 hover:text-white hover:bg-white/5' }}">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 20l-5.447-2.724A1 1 0 013 16.382V5.618a1 1 0 011.447-.894L9 7m0 13l6-3m-6 3V7m6 10l4.553 2.276A1 1 0 0021 18.382V7.618a1 1 0 00-.553-.894L15 4m0 13V4m0 0L9 7"></path>
                    </svg>
                    <span>Transport Hub</span>
                </a>
            </div>

            <div class="mb-8">
                <span class="text-[10px] font-bold text-gray-500 uppercase tracking-widest mb-4 block pl-4">System</span>
                <a href="{{ route('admin.transactions.index') }}" class="flex items-center space-x-3 px-4 py-3 rounded-[15px] font-semibold transition mb-1 {{ request()->routeIs('admin.transactions.*') ? 'bg-primary text-white shadow-lg shadow-orange-500/20' : 'text-gray-400 hover:text-white hover:bg-white/5' }}">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 10h18M7 15h1m4 0h1m-7 4h12a3 3 0 003-3V8a3 3 0 00-3-3H6a3 3 0 00-3 3v8a3 3 0 003 3z"></path>
                    </svg>
                    <span>Transactions</span>
                </a>
                <a href="{{ route('admin.settings') }}" class="flex items-center space-x-3 px-4 py-3 rounded-[15px] font-semibold transition {{ request()->routeIs('admin.settings') ? 'bg-primary text-white shadow-lg shadow-orange-500/20' : 'text-gray-400 hover:text-white hover:bg-white/5' }}">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z"></path>
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path>
                    </svg>
                    <span>Settings</span>
                </a>
            </div>
        </div>

        <div class="mt-auto p-8 border-t border-white/10">
            <form action="{{ route('admin.logout') }}" method="POST">
                @csrf
                <button type="submit" class="w-full py-3 bg-white/5 text-white rounded-[15px] font-semibold hover:bg-white/10 transition border border-white/10 flex items-center justify-center space-x-2">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path>
                    </svg>
                    <span>Logout</span>
                </button>
            </form>
        </div>
    </aside>

    <!-- Main Content -->
    <main class="flex-1 ml-0 lg:ml-[280px] min-h-screen transition-all duration-300 w-full flex flex-col relative overflow-x-hidden">

        <!-- Top Header -->
        <header class="sticky top-0 z-20 hidden lg:flex items-center justify-between bg-white/95 backdrop-blur-md px-10 py-4 border-b border-gray-100">
            <!-- Search Bar -->
            <div class="relative w-full max-w-md hidden md:block">
                <div class="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                    <svg class="w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path>
                    </svg>
                </div>
                <input type="text" class="w-full pl-12 pr-12 py-2.5 bg-gray-50 border-none rounded-[15px] text-sm focus:ring-2 focus:ring-primary/20 text-secondary font-medium" placeholder="Search pages, tools, settings...">
                <div class="absolute inset-y-0 right-0 pr-4 flex items-center pointer-events-none">
                    <span class="text-[10px] font-bold text-gray-400 bg-white px-2 py-1 rounded-md shadow-sm border border-gray-100">/</span>
                </div>
            </div>

            <!-- Right Actions -->
            <div class="flex items-center space-x-6 ml-auto">

                <!-- User Profile -->
                @php
                $user = Auth::user();
                $name = $user ? strtoupper($user->name) : 'ADMINISTRATOR';
                $role = 'MERCHANT';
                $initials = $user ? strtoupper(substr($user->name, 0, 2)) : 'QI';
                @endphp
                <div class="flex items-center space-x-3 cursor-pointer group">
                    <div class="w-10 h-10 rounded-[12px] bg-secondary text-white flex items-center justify-center font-black text-sm shadow-md group-hover:bg-primary transition">
                        {{ $initials }}
                    </div>
                    <div class="text-left">
                        <div class="text-sm font-black text-secondary leading-tight group-hover:text-primary transition">{{ $name }}</div>
                        <div class="text-[10px] font-bold text-gray-400 uppercase tracking-widest">{{ $role }}</div>
                    </div>
                    <svg class="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                </div>
            </div>
        </header>

        <div class="p-4 flex-1 mt-16 lg:mt-0">
            @yield('content')
        </div>
    </main>

    <script>
        const btn = document.getElementById('mobile-menu-btn');
        const sidebar = document.getElementById('admin-sidebar');
        const overlay = document.getElementById('sidebar-overlay');

        function toggleMenu() {
            sidebar.classList.toggle('-left-[280px]');
            sidebar.classList.toggle('left-0');
            overlay.classList.toggle('hidden');
        }

        if (btn) btn.addEventListener('click', toggleMenu);
        if (overlay) overlay.addEventListener('click', toggleMenu);
    </script>
    @yield('scripts')
</body>

</html>