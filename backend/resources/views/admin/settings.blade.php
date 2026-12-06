@extends('layouts.admin')

@section('content')
<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">Platform Settings</h1>
        <p class="text-gray-500 font-medium">Configure ecosystem parameters and commissions</p>
    </div>
</div>

<div class="grid grid-cols-1 xl:grid-cols-2 gap-8">
    <div class="card p-0 overflow-hidden">
        <div class="bg-secondary/5 px-8 py-6 border-b border-gray-100">
            <h3 class="text-xl font-black text-secondary tracking-tight">Revenue & Commission</h3>
        </div>
        <div class="p-8">
            <form action="{{ route('admin.settings.update') }}" method="POST" class="space-y-6">
                @csrf
                <div>
                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Global Ride Commission (%)</label>
                    <input type="number" name="commission" value="10" placeholder="e.g. 15" class="w-full bg-gray-50 border-none px-5 py-4 rounded-[15px] focus:outline-none focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    <p class="text-xs text-gray-500 mt-2 font-medium">Percentage of total fare MetroDrop keeps for ride logistics.</p>
                </div>

                <div>
                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Withdrawal Fee (₦)</label>
                    <input type="number" name="withdrawal_fee" value="50" placeholder="e.g. 100" class="w-full bg-gray-50 border-none px-5 py-4 rounded-[15px] focus:outline-none focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    <p class="text-xs text-gray-500 mt-2 font-medium">Fixed fee applied to each driver/rider withdrawal.</p>
                </div>

                <button type="submit" class="w-full bg-primary text-white font-bold py-4 rounded-[15px] hover:bg-orange-600 transition shadow-lg shadow-orange-500/30 hover:-translate-y-1 mt-4">
                    Save Financial Parameters
                </button>
            </form>
        </div>
    </div>

    <div class="card p-0 overflow-hidden">
        <div class="bg-secondary/5 px-8 py-6 border-b border-gray-100">
            <h3 class="text-xl font-black text-secondary tracking-tight">Growth & Referrals</h3>
        </div>
        <div class="p-8">
            <form action="{{ route('admin.settings.update') }}" method="POST" class="space-y-6">
                @csrf
                <div>
                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Referral Reward (₦)</label>
                    <input type="number" name="referral_reward" value="1000" placeholder="e.g. 500" class="w-full bg-gray-50 border-none px-5 py-4 rounded-[15px] focus:outline-none focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    <p class="text-xs text-gray-500 mt-2 font-medium">Bonus given to the referrer after the first completed ride.</p>
                </div>

                <div>
                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Welcome Bonus (₦)</label>
                    <input type="number" name="welcome_bonus" value="0" placeholder="e.g. 200" class="w-full bg-gray-50 border-none px-5 py-4 rounded-[15px] focus:outline-none focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    <p class="text-xs text-gray-500 mt-2 font-medium">Initial wallet balance for new signups.</p>
                </div>

                <button type="submit" class="w-full bg-primary text-white font-bold py-4 rounded-[15px] hover:bg-orange-600 transition shadow-lg shadow-orange-500/30 hover:-translate-y-1 mt-4">
                    Update Growth Strategy
                </button>
            </form>
        </div>
    </div>
</div>

<div class="mt-8 card p-0 overflow-hidden">
    <div class="bg-secondary/5 px-8 py-6 border-b border-gray-100">
        <h3 class="text-xl font-black text-secondary tracking-tight">Legal & CMS Pages</h3>
        <p class="text-sm text-gray-500 mt-1">Update the content for the app's legal and informational pages (HTML supported).</p>
    </div>
    <div class="p-8">
        <form action="{{ route('admin.settings.update') }}" method="POST" class="space-y-6">
            @csrf
            
            @php
                $pages = [
                    'privacy_policy' => 'Privacy Policy',
                    'terms_and_conditions' => 'Terms & Conditions',
                    'about_us' => 'About Us',
                    'legal' => 'Legal',
                    'disclaimer' => 'Disclaimer'
                ];
            @endphp

            @foreach($pages as $key => $label)
            <div>
                <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">{{ $label }}</label>
                <textarea name="{{ $key }}" rows="4" placeholder="Enter {{ $label }} content here..." class="w-full bg-gray-50 border-none px-5 py-4 rounded-[15px] focus:outline-none focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">{{ \App\Models\Setting::get($key, '') }}</textarea>
            </div>
            @endforeach

            <button type="submit" class="w-full md:w-auto px-8 bg-primary text-white font-bold py-4 rounded-[15px] hover:bg-orange-600 transition shadow-lg shadow-orange-500/30 hover:-translate-y-1 mt-4">
                Save CMS Pages
            </button>
        </form>
    </div>
</div>
@endsection
