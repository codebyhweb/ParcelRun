<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ParcelRun - Admin Login</title>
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
</head>

<body class="bg-light font-sans text-secondary min-h-screen flex items-center justify-center p-6 relative overflow-hidden">
    <!-- Background Decoration -->
    <div class="absolute top-[-10%] right-[-5%] w-[40%] h-[40%] bg-primary/10 rounded-full blur-[120px]"></div>
    <div class="absolute bottom-[-10%] left-[-5%] w-[40%] h-[40%] bg-secondary/10 rounded-full blur-[120px]"></div>

    <div class="bg-white p-8 md:p-10 rounded-3xl shadow-2xl w-full max-w-md relative z-10 border border-gray-100">
        <div class="text-center mb-10">
            <h1 class="text-3xl font-black text-secondary tracking-tight mb-2">ParcelRun</h1>
            <p class="text-gray-400 font-medium text-sm tracking-wider uppercase">Administrative Control Panel</p>
        </div>

        @if($errors->any())
        <div class="bg-red-50 text-red-500 p-4 rounded-xl text-sm font-semibold mb-6 border border-red-100">
            {{ $errors->first() }}
        </div>
        @endif

        <form action="{{ route('admin.login.post') }}" method="POST" class="space-y-6">
            @csrf
            <div>
                <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Email Address</label>
                <input type="email" name="email" placeholder="admin@parcelrun.example" required
                    class="w-full bg-gray-50 border border-gray-200 text-secondary px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary focus:ring-2 focus:ring-primary/20 transition font-medium">
            </div>
            <div>
                <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Password</label>
                <input type="password" name="password" placeholder="••••••••" required
                    class="w-full bg-gray-50 border border-gray-200 text-secondary px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary focus:ring-2 focus:ring-primary/20 transition font-medium">
            </div>
            <button type="submit" class="w-full bg-primary text-white font-bold py-4 rounded-[15px] hover:bg-orange-600 transition shadow-lg shadow-orange-500/30 hover:-translate-y-1 mt-4">
                AUTHENTICATE
            </button>
        </form>
    </div>
</body>

</html>