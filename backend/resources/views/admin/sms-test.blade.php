@extends('layouts.admin')

@section('content')
<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">Test SMS</h1>
        <p class="text-gray-500 font-medium">Send a test OTP message to verify Strowallet SMS integration</p>
    </div>
</div>

@if (session('success'))
    <div class="mb-6 p-5 bg-green-50 border border-green-200 rounded-[20px] text-green-700 font-medium">
        {{ session('success') }}
    </div>
@elseif (session('error'))
    <div class="mb-6 p-5 bg-red-50 border border-red-200 rounded-[20px] text-red-600 font-medium">
        {{ session('error') }}
    </div>
@endif

<div class="card">
    <div class="flex items-center justify-between mb-6">
        <h3 class="text-xl font-black text-secondary tracking-tight">Send Test SMS</h3>
    </div>

    <form action="{{ route('admin.otps.test-sms.send') }}" method="POST">
        @csrf

        <div class="mb-6">
            <label class="block text-sm font-bold text-secondary mb-2">Phone Number</label>
            <input type="text" name="phone" required
                   class="w-full bg-gray-50 border-none px-5 py-4 rounded-[15px] text-sm focus:ring-2 focus:ring-primary/20 text-secondary font-medium"
                   placeholder="e.g. 08012345678 or 2348012345678"
                   value="{{ old('phone') }}">
            <p class="mt-2 text-xs text-gray-400">Accepts: 080..., 80..., 23480..., +23480...</p>
        </div>

        <button type="submit"
                class="w-full bg-primary text-white font-bold py-4 rounded-[15px] shadow-lg shadow-orange-500/30 hover:shadow-xl hover:shadow-orange-500/40 transition-all duration-300">
            Send Test SMS
        </button>
    </form>
</div>
@endsection
