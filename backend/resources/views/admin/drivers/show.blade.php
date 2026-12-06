@extends('layouts.admin')

@section('content')
<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <a href="{{ route('admin.drivers.index') }}" class="text-gray-500 hover:text-primary transition font-bold text-sm flex items-center space-x-1 mb-2">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path></svg>
            <span>Back to Drivers</span>
        </a>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">Driver Profile</h1>
        <p class="text-gray-500 font-medium">Manage verification, vehicle details, and rides for {{ $driver->user->name }}.</p>
    </div>
    <div class="flex items-center space-x-3">
        <a href="{{ route('admin.drivers.edit', $driver) }}" class="bg-white border-2 border-primary text-primary hover:bg-primary hover:text-white px-6 py-2.5 rounded-[15px] font-bold text-sm transition shadow-sm flex items-center space-x-2">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"></path></svg>
            <span>Edit Driver</span>
        </a>
        @if(!$driver->is_verified)
        <form action="{{ route('admin.drivers.approve', $driver) }}" method="POST">
            @csrf
            <button type="submit" class="bg-green-500 text-white px-6 py-2.5 rounded-[15px] font-bold text-sm shadow-lg shadow-green-500/30 hover:-translate-y-0.5 transition flex items-center space-x-2">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
                <span>Approve Verification</span>
            </button>
        </form>
        @endif
        <button onclick="document.getElementById('deleteModal').classList.remove('hidden')" class="bg-red-50 text-red-600 hover:bg-red-500 hover:text-white px-6 py-2.5 rounded-[15px] font-bold text-sm transition flex items-center space-x-2">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path></svg>
            <span>Delete</span>
        </button>
    </div>
</div>

<!-- Delete Modal -->
<div id="deleteModal" class="fixed inset-0 bg-secondary/80 backdrop-blur-sm z-50 hidden flex items-center justify-center">
    <div class="bg-white w-full max-w-md rounded-[24px] p-8 m-4 shadow-2xl relative animate-bounce-in">
        <div class="w-16 h-16 bg-red-100 rounded-full flex items-center justify-center text-red-500 mx-auto mb-6">
            <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"></path></svg>
        </div>
        <h3 class="text-2xl font-black text-secondary tracking-tight text-center mb-2">Delete Driver?</h3>
        <p class="text-gray-500 text-center mb-8 font-medium">Are you sure you want to delete <span class="text-secondary font-bold">{{ $driver->user->name }}</span>? Their vehicle and account access will be revoked.</p>
        <div class="flex items-center space-x-4">
            <button type="button" onclick="document.getElementById('deleteModal').classList.add('hidden')" class="flex-1 bg-gray-50 text-gray-600 font-bold py-3.5 rounded-[15px] hover:bg-gray-100 transition">Cancel</button>
            <form action="{{ route('admin.drivers.destroy', $driver) }}" method="POST" class="flex-1">
                @csrf
                @method('DELETE')
                <button type="submit" class="w-full bg-red-500 text-white font-bold py-3.5 rounded-[15px] hover:bg-red-600 transition shadow-lg shadow-red-500/30">Yes, Delete</button>
            </form>
        </div>
    </div>
</div>

<div class="grid grid-cols-1 xl:grid-cols-3 gap-8">
    <!-- Left Column: Identity & Vehicle -->
    <div class="space-y-8">
        <!-- Profile Card -->
        <div class="card relative pt-20">
            <div class="absolute top-0 left-0 w-full h-24 bg-gradient-to-r from-primary/10 to-orange-400/10 rounded-t-[24px]"></div>
            
            <div class="text-center relative">
                <div class="w-24 h-24 rounded-full bg-primary/10 flex items-center justify-center text-primary font-black text-3xl mb-4 border-4 border-white shadow-sm ring-4 ring-primary/5 mx-auto -mt-12">
                    {{ strtoupper(substr($driver->user->name, 0, 2)) }}
                </div>
                <h2 class="text-2xl font-black text-secondary tracking-tight text-center">{{ $driver->user->name }}</h2>
                <div class="text-gray-500 font-medium text-sm mt-1 mb-4 flex items-center justify-center space-x-2">
                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 8l7.89 5.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z"></path></svg>
                    <span>{{ $driver->user->email }}</span>
                </div>
                
                @if($driver->status === 'active' || $driver->status === 'verified')
                    <span class="bg-green-50 text-green-600 px-4 py-1.5 rounded-[15px] text-xs font-black tracking-widest uppercase mb-6 inline-block">Active</span>
                @elseif($driver->status === 'pending')
                    <span class="bg-orange-50 text-orange-600 px-4 py-1.5 rounded-[15px] text-xs font-black tracking-widest uppercase mb-6 inline-block">Pending Approval</span>
                @elseif($driver->status === 'suspended')
                    <span class="bg-red-50 text-red-600 px-4 py-1.5 rounded-[15px] text-xs font-black tracking-widest uppercase mb-6 inline-block">Suspended</span>
                @endif
                
                <div class="mt-2 space-y-3 text-left">
                    <div class="flex items-center text-gray-600 bg-gray-50 p-3 rounded-xl">
                        <svg class="w-5 h-5 mr-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z"></path></svg>
                        <span class="font-medium text-sm">{{ $driver->user->phone }}</span>
                    </div>
                    @if($driver->user->date_of_birth)
                    <div class="flex items-center text-gray-600 bg-gray-50 p-3 rounded-xl">
                        <svg class="w-5 h-5 mr-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"></path></svg>
                        <span class="font-medium text-sm">{{ \Carbon\Carbon::parse($driver->user->date_of_birth)->age }} years old ({{ \Carbon\Carbon::parse($driver->user->date_of_birth)->format('M d, Y') }})</span>
                    </div>
                    @endif
                </div>
            </div>
        </div>

        <!-- Vehicle Details -->
        <div class="card p-0 overflow-hidden">
            <div class="bg-gray-50 border-b border-gray-100 px-8 py-6 flex items-center space-x-3">
                <svg class="w-6 h-6 text-primary" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7h12m0 0l-4-4m4 4l-4 4m0 6H4m0 0l4 4m-4-4l4-4"></path></svg>
                <h3 class="text-xl font-black text-secondary tracking-tight">Vehicle Details</h3>
            </div>
            <div class="p-8 grid grid-cols-2 gap-6">
                <div>
                    <div class="text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-1">Make & Model</div>
                    <div class="font-black text-secondary text-lg">{{ $driver->vehicle_model }}</div>
                </div>
                <div>
                    <div class="text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-1">Vehicle Color</div>
                    <div class="font-black text-secondary text-lg">{{ $driver->vehicle_color }}</div>
                </div>
                <div>
                    <div class="text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-1">Vehicle Year</div>
                    <div class="font-black text-secondary text-lg">{{ $driver->vehicle_year ?? 'N/A' }}</div>
                </div>
                <div>
                    <div class="text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-1">Features</div>
                    <div class="font-bold text-gray-600 text-sm">{{ $driver->vehicle_doors ?? 4 }} Doors &bull; {{ $driver->has_ac ? 'A/C' : 'No A/C' }}</div>
                </div>
                <div class="col-span-2">
                    <div class="text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-1">License Plate</div>
                    <div class="font-mono bg-yellow-100 text-yellow-800 px-3 py-1 rounded-md text-lg font-black inline-block tracking-widest">{{ $driver->license_plate }}</div>
                </div>
                <div class="col-span-2">
                    <div class="text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-1">Driver License ID</div>
                    <div class="font-black text-secondary">{{ $driver->license_number ?? 'Not Provided' }}</div>
                </div>
            </div>
        </div>

        <!-- Compliance & Documents -->
        <div class="card p-0 overflow-hidden">
            <div class="bg-gray-50 border-b border-gray-100 px-8 py-6 flex items-center justify-between">
                <div class="flex items-center space-x-3">
                    <svg class="w-6 h-6 text-primary" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"></path></svg>
                    <h3 class="text-xl font-black text-secondary tracking-tight">Compliance</h3>
                </div>
                @if($driver->background_check_status === 'passed')
                    <span class="bg-green-100 text-green-700 px-2 py-1 rounded text-[10px] font-bold uppercase tracking-wider">Passed Check</span>
                @elseif($driver->background_check_status === 'failed')
                    <span class="bg-red-100 text-red-700 px-2 py-1 rounded text-[10px] font-bold uppercase tracking-wider">Check Failed</span>
                @else
                    <span class="bg-orange-100 text-orange-700 px-2 py-1 rounded text-[10px] font-bold uppercase tracking-wider">Pending Check</span>
                @endif
            </div>
            <div class="p-8 space-y-4">
                @php
                    $docs = [
                        'National ID / Passport' => $driver->national_id_path,
                        'LASDRI Card' => $driver->lasdri_card_path,
                        'Proof of Ownership' => $driver->proof_of_ownership_path,
                        'Insurance' => $driver->insurance_path,
                        'Roadworthiness' => $driver->roadworthiness_path,
                        'Hackney Permit' => $driver->hackney_permit_path,
                    ];
                @endphp
                
                @foreach($docs as $name => $path)
                    <div class="flex items-center justify-between border-b border-gray-50 pb-3 last:border-0 last:pb-0">
                        <span class="text-sm font-bold text-gray-600">{{ $name }}</span>
                        @if($path)
                            <a href="{{ asset('storage/' . $path) }}" target="_blank" class="text-xs font-black text-primary hover:underline flex items-center space-x-1">
                                <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"></path><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"></path></svg>
                                <span>View</span>
                            </a>
                        @else
                            <span class="text-xs font-bold text-red-400">Missing</span>
                        @endif
                    </div>
                @endforeach
            </div>
        </div>
    </div>

    <!-- Right Column: Stats & History -->
    <div class="xl:col-span-2 space-y-8">
        
        <div class="grid grid-cols-1 md:grid-cols-2 gap-8">
            <!-- Earnings -->
            <div class="card p-0 overflow-hidden flex flex-col justify-between">
                <div class="bg-secondary/5 border-b border-gray-100 px-8 py-6 flex justify-between items-center">
                    <h3 class="text-xl font-black text-secondary tracking-tight">Total Earnings</h3>
                    <svg class="w-6 h-6 text-green-500" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
                </div>
                <div class="p-8">
                    <div class="text-4xl font-black text-green-600">₦{{ number_format($driver->user->wallet->balance ?? 0, 2) }}</div>
                    <p class="text-sm font-medium text-gray-500 mt-2">Available wallet balance.</p>
                </div>
            </div>

            <!-- Stats -->
            <div class="card p-0 overflow-hidden flex flex-col justify-between">
                <div class="bg-secondary/5 border-b border-gray-100 px-8 py-6 flex justify-between items-center">
                    <h3 class="text-xl font-black text-secondary tracking-tight">Performance</h3>
                    <svg class="w-6 h-6 text-primary" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 7h8m0 0v8m0-8l-8 8-4-4-6 6"></path></svg>
                </div>
                <div class="p-8">
                    <div class="flex justify-between items-end">
                        <div>
                            <div class="text-4xl font-black text-secondary">{{ count($driver->user->rides ?? []) }}</div>
                            <p class="text-sm font-medium text-gray-500 mt-2">Total Trips Completed</p>
                        </div>
                        <div class="bg-orange-50 text-orange-600 px-3 py-1 rounded-full text-xs font-bold tracking-widest">TOP 10%</div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Recent Trips -->
        <div class="card p-0 overflow-hidden">
            <div class="px-8 py-6 border-b border-gray-100 flex items-center justify-between">
                <h3 class="text-xl font-black text-secondary tracking-tight">Recent Trips Hosted</h3>
            </div>
            <div class="p-8">
                @if($driver->user->rides && $driver->user->rides->count() > 0)
                <div class="divide-y divide-gray-50">
                    @foreach($driver->user->rides->take(5) as $ride)
                        <div class="flex items-center justify-between py-4">
                            <div class="flex items-center space-x-4">
                                <div class="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center text-primary">
                                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"></path><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 11a3 3 0 11-6 0 3 3 0 016 0z"></path></svg>
                                </div>
                                <div>
                                    <div class="font-black text-secondary">{{ $ride->pickup_location }} <span class="text-gray-400 mx-1">→</span> {{ $ride->dropoff_location }}</div>
                                    <div class="text-xs font-bold text-gray-400 mt-1">{{ $ride->created_at->diffForHumans() }}</div>
                                </div>
                            </div>
                            <div class="text-right">
                                <div class="font-black text-secondary">₦{{ number_format($ride->fare, 2) }}</div>
                                <div class="text-[10px] font-bold text-green-500 uppercase tracking-widest mt-1">{{ $ride->status }}</div>
                            </div>
                        </div>
                    @endforeach
                </div>
                @else
                    <div class="text-center py-10">
                        <div class="text-4xl mb-4">🛣️</div>
                        <h4 class="text-lg font-black text-secondary mb-1">No trips yet</h4>
                        <p class="text-gray-500 font-medium text-sm">This driver hasn't completed any rides.</p>
                    </div>
                @endif
            </div>
        </div>
    </div>
</div>
@endsection
