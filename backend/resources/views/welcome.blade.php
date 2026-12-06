@extends('layouts.app')

@section('content')
<!-- 1. Hero Section (Bolt Style) -->
<section class="relative min-h-[90vh] lg:h-screen w-full flex items-center pt-24 pb-16 overflow-hidden">
    <!-- Background Image -->
    <div class="absolute inset-0 z-0 bg-black">
        <img src="https://images.unsplash.com/photo-1469285994282-454ceb49e63c?q=80&w=2071&auto=format&fit=crop" alt="Fast Car" class="w-full h-full object-cover opacity-60">
        <!-- Overlay -->
        <div class="absolute inset-0 bg-gradient-to-r from-black/80 via-black/40 to-transparent"></div>
    </div>

    <div class="container mx-auto px-6 md:px-12 lg:px-20 relative z-10">
        <div class="max-w-2xl text-left pt-12">
            <h1 class="text-5xl md:text-6xl lg:text-7xl font-black text-white leading-tight mb-6 tracking-tight drop-shadow-lg">
                ParcelRun is coming<br>for everyone
            </h1>
            <p class="text-lg md:text-xl text-gray-200 mb-10 font-medium leading-relaxed drop-shadow-md">
                ParcelRun is partnering with the best drivers to bring you the most reliable ride and interstate travel experience across the country.
            </p>
            <a href="/admin/login" class="inline-block bg-primary text-white px-8 py-3.5 rounded-[15px] font-bold text-lg hover:bg-orange-600 transition duration-300 shadow-xl hover:-translate-y-1">
                Get ParcelRun
            </a>
        </div>
    </div>
</section>

<!-- 2. Brands Section -->
<section class="py-16 bg-white border-b border-gray-100">
    <div class="container mx-auto px-6 text-center">
        <p class="text-gray-400 font-semibold uppercase tracking-widest mb-8 text-sm">Trusted by 50+ Global Brands</p>
        <div class="flex flex-wrap justify-center items-center gap-10 md:gap-20 opacity-40 hover:opacity-100 grayscale hover:grayscale-0 transition-all duration-500">
            <div class="text-2xl font-black tracking-tighter">TESLA</div>
            <div class="text-2xl font-black tracking-tighter">NISSAN</div>
            <div class="text-2xl font-black tracking-tighter">BMW</div>
            <div class="text-2xl font-black tracking-tighter">CHEVROLET</div>
            <div class="text-2xl font-black tracking-tighter">FORD</div>
        </div>
    </div>
</section>

<!-- 4. Features Section -->
<section class="py-24 bg-white overflow-hidden">
    <div class="container mx-auto px-6 flex flex-col md:flex-row items-center gap-16">
        <div class="md:w-1/2 relative group">
            <div class="absolute -inset-10 bg-primary/20 rounded-full blur-3xl transition duration-1000 group-hover:scale-110"></div>
            <img src="https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?ixlib=rb-4.0.3&auto=format&fit=crop&w=1000&q=80" alt="Features Car" class="relative z-10 rounded-[25px] shadow-2xl border-4 border-white transform transition duration-700 hover:-rotate-1">
        </div>
        <div class="md:w-1/2">
            <h2 class="text-5xl font-black text-secondary mb-2 leading-tight">Book a ride now <span class="text-primary">in your</span></h2>
            <h2 class="text-5xl font-black text-primary mb-12 leading-tight">hand. <span class="text-secondary">Try it now!</span></h2>

            <div class="space-y-10">
                <div class="flex items-start space-x-6 group">
                    <div class="bg-primary/10 p-4 rounded-[25px] text-primary group-hover:bg-primary group-hover:text-white transition duration-300">
                        <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                        </svg>
                    </div>
                    <div>
                        <h3 class="text-2xl font-bold text-secondary mb-2">A lot of price range</h3>
                        <p class="text-gray-500 text-base leading-relaxed">Don't need to worry choosing a car that matches your budget, we serve cars with a lot of price variant.</p>
                    </div>
                </div>
                <div class="flex items-start space-x-6 group">
                    <div class="bg-primary/10 p-4 rounded-[25px] text-primary group-hover:bg-primary group-hover:text-white transition duration-300">
                        <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M18.364 5.636l-3.536 3.536m0 5.656l3.536 3.536M9.172 9.172L5.636 5.636m3.536 9.192l-3.536 3.536M21 12a9 9 0 11-18 0 9 9 0 0118 0zm-5 0a4 4 0 11-8 0 4 4 0 018 0z"></path>
                        </svg>
                    </div>
                    <div>
                        <h3 class="text-2xl font-bold text-secondary mb-2">Technical Support guaranteed</h3>
                        <p class="text-gray-500 text-base leading-relaxed">Our dedicated technical support team is available no matter when you encounter an issue.</p>
                    </div>
                </div>
                <div class="flex items-start space-x-6 group">
                    <div class="bg-primary/10 p-4 rounded-[25px] text-primary group-hover:bg-primary group-hover:text-white transition duration-300">
                        <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                        </svg>
                    </div>
                    <div>
                        <h3 class="text-2xl font-bold text-secondary mb-2">24 hours availability</h3>
                        <p class="text-gray-500 text-base leading-relaxed">Your driver will arrive promptly allowing you to proceed without unnecessary delays.</p>
                    </div>
                </div>
                <div class="flex items-start space-x-6 group">
                    <div class="bg-primary/10 p-4 rounded-[25px] text-primary group-hover:bg-primary group-hover:text-white transition duration-300">
                        <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
                        </svg>
                    </div>
                    <div>
                        <h3 class="text-2xl font-bold text-secondary mb-2">Expert Driver Service</h3>
                        <p class="text-gray-500 text-base leading-relaxed">Trust in their expertise to navigate through traffic and ensure your safety throughout the journey.</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- 5. Showcase Section -->
<section class="py-32 bg-gradient-to-b from-secondary to-dark text-white overflow-hidden relative">
    <div class="absolute top-0 right-0 w-1/3 h-1/2 bg-primary/5 blur-[120px]"></div>
    <div class="absolute bottom-0 left-0 w-1/3 h-1/2 bg-secondary/5 blur-[120px]"></div>

    <div class="container mx-auto px-6 relative z-10">
        <div class="text-center mb-16">
            <h2 class="text-5xl font-black mb-4">Our Premium Services</h2>
            <p class="text-primary font-bold uppercase tracking-[0.2em] text-sm">City Rides & Interstate Travel</p>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-8 max-w-6xl mx-auto">
            <!-- City Ride Card -->
            <div class="bg-white rounded-[25px] p-8 text-left text-secondary group hover:-translate-y-2 transition duration-500 shadow-2xl relative overflow-hidden flex flex-col h-full">
                <div class="absolute top-0 right-0 w-32 h-32 bg-primary/10 rounded-bl-[100px] -z-10 group-hover:scale-110 transition duration-500"></div>
                <h3 class="text-3xl font-black mb-4">City Ride Booking</h3>
                <p class="text-gray-500 mb-8 leading-relaxed">Navigate the city with ease. Our premium city rides offer comfort, safety, and reliability for your daily commute or special outings.</p>
                
                <div class="mt-auto relative h-48 rounded-[25px] overflow-hidden mb-8">
                    <img src="https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80" alt="City Ride" class="w-full h-full object-cover transform group-hover:scale-105 transition duration-700">
                    <div class="absolute inset-0 bg-gradient-to-t from-black/50 to-transparent"></div>
                    <div class="absolute bottom-4 left-4 text-white">
                        <span class="block text-sm font-bold uppercase tracking-wider text-primary">Starting at</span>
                        <span class="text-2xl font-black">$20 <span class="text-sm font-medium opacity-80">/ trip</span></span>
                    </div>
                </div>

                <a href="/ride" class="block text-center w-full bg-secondary text-white py-4 rounded-[15px] font-bold text-lg hover:bg-primary transition shadow-lg">Book a Ride</a>
            </div>

            <!-- Interstate Travel Card -->
            <div class="bg-secondary rounded-[25px] p-8 text-left text-white group hover:-translate-y-2 transition duration-500 shadow-2xl border border-white/10 relative overflow-hidden flex flex-col h-full">
                <div class="absolute top-0 right-0 w-32 h-32 bg-primary/20 rounded-bl-[100px] -z-10 group-hover:scale-110 transition duration-500"></div>
                <h3 class="text-3xl font-black mb-4 text-primary">Interstate Travel</h3>
                <p class="text-gray-400 mb-8 leading-relaxed">Travel across states in luxury. Whether it's a business trip or a family vacation, our interstate fleet guarantees a smooth journey.</p>
                
                <div class="mt-auto relative h-48 rounded-[25px] overflow-hidden mb-8">
                    <img src="https://images.unsplash.com/photo-1494976388531-d1058494cdd8?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80" alt="Interstate Travel" class="w-full h-full object-cover transform group-hover:scale-105 transition duration-700">
                    <div class="absolute inset-0 bg-gradient-to-t from-black/50 to-transparent"></div>
                    <div class="absolute bottom-4 left-4 text-white">
                        <span class="block text-sm font-bold uppercase tracking-wider text-primary">Starting at</span>
                        <span class="text-2xl font-black">$150 <span class="text-sm font-medium opacity-80">/ trip</span></span>
                    </div>
                </div>

                <a href="/interstate" class="block text-center w-full bg-primary text-white py-4 rounded-[15px] font-bold text-lg hover:bg-orange-600 transition shadow-lg">Book Travel</a>
            </div>
        </div>
    </div>
</section>

<!-- 6. Testimonials Section -->
<section class="py-32 bg-white relative overflow-hidden">
    <!-- Decoration -->
    <div class="absolute top-1/2 right-0 w-1/3 h-full bg-gradient-to-l from-gray-100 to-transparent transform -translate-y-1/2"></div>

    <div class="container mx-auto px-6 text-center relative z-10">
        <h2 class="text-5xl font-black text-secondary mb-4">What people are saying</h2>
        <p class="text-gray-500 font-medium text-lg mb-20">What our lovely customer said for our service</p>

        <div class="flex flex-col lg:flex-row max-w-6xl mx-auto items-center gap-16">
            <!-- Card -->
            <div class="bg-white p-8 rounded-[25px] shadow-2xl lg:w-1/2 text-left relative z-10 border border-gray-100">
                <svg class="w-12 h-12 text-primary/20 absolute top-8 left-8" fill="currentColor" viewBox="0 0 24 24">
                    <path d="M14.017 21v-7.391c0-5.704 3.731-9.57 8.983-10.609l.995 2.151c-2.432.917-3.995 3.638-3.995 5.849h4v10h-9.983zm-14.017 0v-7.391c0-5.704 3.748-9.57 9-10.609l.996 2.151c-2.433.917-3.996 3.638-3.996 5.849h3.983v10h-9.983z" />
                </svg>
                <p class="text-gray-600 text-lg leading-relaxed mb-10 relative z-10 pt-4 font-medium italic">
                    "ParcelRun made exploring the city stress-free. The compact car was perfect for navigating tight streets, and the fuel efficiency saved me money. Excellent service, and the return was a snap. Two thumbs up!"
                </p>
                <div class="flex items-center space-x-4 border-t border-gray-100 pt-8">
                    <div class="w-16 h-16 rounded-full bg-primary flex items-center justify-center text-white text-2xl font-bold shadow-lg">S</div>
                    <div>
                        <h4 class="font-black text-secondary text-xl">Sophie L</h4>
                        <p class="text-primary font-bold text-sm uppercase tracking-wider">City Explorer</p>
                    </div>
                </div>
            </div>

            <!-- Graphic -->
            <div class="lg:w-1/2 relative h-[500px] w-full flex items-center justify-center">
                <div class="absolute inset-0 bg-gradient-to-r from-transparent to-primary/10 rounded-full blur-3xl opacity-50"></div>
                <!-- Network of avatars -->
                <div class="relative w-full h-full max-w-md mx-auto">
                    <img src="https://i.pravatar.cc/150?u=1" class="absolute top-10 left-10 w-20 h-20 rounded-full border-[6px] border-white shadow-xl transform hover:scale-110 transition duration-300">
                    <img src="https://i.pravatar.cc/150?u=2" class="absolute top-24 right-10 w-24 h-24 rounded-full border-[6px] border-white shadow-xl transform hover:scale-110 transition duration-300">
                    <img src="https://i.pravatar.cc/150?u=3" class="absolute bottom-24 left-1/4 w-32 h-32 rounded-full border-[6px] border-primary shadow-2xl z-20 transform hover:scale-110 transition duration-300">
                    <img src="https://i.pravatar.cc/150?u=4" class="absolute bottom-10 right-20 w-20 h-20 rounded-full border-[6px] border-white shadow-xl transform hover:scale-110 transition duration-300">
                    <img src="https://i.pravatar.cc/150?u=5" class="absolute top-1/2 right-1/3 w-16 h-16 rounded-full border-[4px] border-white shadow-lg transform hover:scale-110 transition duration-300">
                </div>
            </div>
        </div>
    </div>
</section>

<!-- 7. App Download Banner -->
<section class="py-20 bg-white">
    <div class="container mx-auto px-6 max-w-6xl">
        <div class="bg-secondary rounded-[25px] p-8 md:p-12 flex flex-col md:flex-row items-center justify-between relative overflow-hidden shadow-2xl">
            <!-- Graphic element -->
            <div class="absolute top-0 right-0 w-[120%] md:w-2/3 h-full bg-primary transform skew-x-12 translate-x-32 hidden md:block"></div>
            <div class="absolute inset-0 bg-gradient-to-r from-secondary via-secondary/80 to-transparent md:hidden"></div>

            <div class="md:w-1/2 relative z-20 text-white mb-12 md:mb-0">
                <h2 class="text-4xl md:text-5xl font-black mb-6 leading-tight">Download ParcelRun<br>for <span class="text-white drop-shadow-md underline decoration-primary decoration-8 underline-offset-8">FREE</span></h2>
                <p class="text-gray-300 mb-10 text-lg">For faster, easier booking and exclusive deals directly from your hand.</p>
                <div class="flex gap-2 sm:gap-4 w-full sm:w-auto">
                    <button class="flex-1 sm:flex-none bg-white text-secondary px-2 sm:px-8 py-3 sm:py-4 rounded-[15px] font-bold flex items-center justify-center space-x-2 sm:space-x-3 hover:bg-gray-100 transition shadow-lg hover:-translate-y-1 text-xs sm:text-base">
                        <svg class="w-5 h-5 sm:w-6 sm:h-6" fill="currentColor" viewBox="0 0 24 24">
                            <path d="M17.05 20.28c-.98.19-2.05.8-3.08.8-1.09 0-2.12-.65-3.14-.65-1.02 0-2.09.65-3.14.65-1.39 0-2.82-.65-3.92-1.74C1.51 16.92.5 13.9.5 10.74c0-3.32 1.9-6.32 4.93-7.85 1.48-.75 3.19-.88 4.79-.38 1.11.35 2.11 1.05 3.01 1.05 1.05 0 2.21-.76 3.48-1.05 1.97-.45 4.09.05 5.59 1.41-3.21 1.94-2.61 6.55.77 7.72-.69 1.96-1.74 3.92-3.35 5.54-.78.78-1.83 2.19-2.67 3.1z" />
                        </svg>
                        <span>App Store</span>
                    </button>
                    <button class="flex-1 sm:flex-none bg-white text-secondary px-2 sm:px-8 py-3 sm:py-4 rounded-[15px] font-bold flex items-center justify-center space-x-2 sm:space-x-3 hover:bg-gray-100 transition shadow-lg hover:-translate-y-1 text-xs sm:text-base">
                        <svg class="w-5 h-5 sm:w-6 sm:h-6" fill="currentColor" viewBox="0 0 24 24">
                            <path d="M3.609 1.814L13.792 12 3.61 22.186a1.98 1.98 0 0 1-.41-.536c-.19-.348-.2-.782-.2-1.222V3.572c0-.44.01-.874.2-1.222.14-.26.26-.436.409-.536zm1.092.366l9.645 5.568 2.235 1.29-3.362 3.362-8.518-10.22zm10.75 6.208l2.97 1.714a1.996 1.996 0 0 1 .978 1.693 1.99 1.99 0 0 1-.978 1.693l-2.97 1.714-2.658-2.658 2.658-2.456zm-1.127 8.358l-2.235 1.29-9.645 5.568 8.518-10.22 3.362 3.362z" />
                        </svg>
                        <span>Google Play</span>
                    </button>
                </div>
            </div>
        </div>
    </div>
</section>
@endsection

