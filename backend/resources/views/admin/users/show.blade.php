@extends('layouts.admin')

@section('content')
<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <a href="{{ route('admin.users.index') }}" class="text-gray-500 hover:text-primary transition font-bold text-sm flex items-center space-x-1 mb-2">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path>
            </svg>
            <span>Back to Users</span>
        </a>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">User Profile</h1>
        <p class="text-gray-500 font-medium">Manage details, wallet, and history for {{ $user->name }}.</p>
    </div>
    <div class="flex items-center space-x-3">
        <a href="{{ route('admin.users.edit', $user) }}" class="bg-white border-2 border-primary text-primary hover:bg-primary hover:text-white px-6 py-2.5 rounded-[15px] font-bold text-sm transition shadow-sm flex items-center space-x-2">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"></path>
            </svg>
            <span>Edit User</span>
        </a>
        <button type="button" onclick="document.getElementById('deleteModal').classList.remove('hidden')" class="bg-red-50 text-red-600 hover:bg-red-600 hover:text-white px-6 py-2.5 rounded-[15px] font-bold text-sm transition shadow-sm flex items-center space-x-2">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
            </svg>
            <span>Delete Account</span>
        </button>
    </div>
</div>

<!-- Delete Confirmation Modal -->
<div id="deleteModal" class="fixed inset-0 z-50 hidden bg-black/40 backdrop-blur-sm flex items-center justify-center p-4 transition-opacity">
    <div class="bg-white rounded-[25px] w-full max-w-md p-8 shadow-2xl">
        <div class="w-16 h-16 bg-red-50 text-red-500 rounded-[15px] flex items-center justify-center mx-auto mb-6">
            <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"></path>
            </svg>
        </div>
        <h3 class="text-2xl font-black text-secondary text-center mb-2">Delete Account?</h3>
        <p class="text-gray-500 text-center mb-8 font-medium">Are you sure you want to delete <span class="text-secondary font-bold">{{ $user->name }}</span>? They will be soft deleted and lose access to the app.</p>
        <div class="flex items-center space-x-4">
            <button type="button" onclick="document.getElementById('deleteModal').classList.add('hidden')" class="flex-1 bg-gray-50 text-gray-600 font-bold py-3.5 rounded-[15px] hover:bg-gray-100 transition">Cancel</button>
            <form action="{{ route('admin.users.destroy', $user) }}" method="POST" class="flex-1">
                @csrf
                @method('DELETE')
                <button type="submit" class="w-full bg-red-500 text-white font-bold py-3.5 rounded-[15px] hover:bg-red-600 transition shadow-lg shadow-red-500/30">Yes, Delete</button>
            </form>
        </div>
    </div>
</div>

<div class="grid grid-cols-1 lg:grid-cols-3 gap-8">

    <!-- Profile & Wallet Column -->
    <div class="lg:col-span-1 space-y-8">

        <!-- Profile Card -->
        <div class="card p-0 overflow-hidden text-center">
            <div class="bg-secondary/5 h-24"></div>
            <div class="px-8 pb-8 relative">
                <div class="w-24 h-24 rounded-[20px] bg-secondary text-white mx-auto -mt-12 flex items-center justify-center font-black text-3xl shadow-xl border-4 border-white mb-4">
                    {{ strtoupper(substr($user->name, 0, 2)) }}
                </div>
                <h2 class="text-xl font-black text-secondary">{{ $user->name }}</h2>
                <div class="flex items-center justify-center space-x-2 mt-1">
                    <div class="text-xs font-bold text-primary uppercase tracking-widest">{{ $user->user_type }}</div>
                    <span class="text-gray-300">•</span>
                    @if($user->status === 'suspended')
                    <div class="bg-red-500/10 text-red-600 px-2 py-0.5 rounded-[8px] text-[10px] font-black tracking-widest uppercase">Suspended</div>
                    @else
                    <div class="bg-green-500/10 text-green-600 px-2 py-0.5 rounded-[8px] text-[10px] font-black tracking-widest uppercase">Active</div>
                    @endif
                </div>

                <div class="mt-6 space-y-3 text-left">
                    <div class="flex items-center text-gray-600 bg-gray-50 p-3 rounded-xl">
                        <svg class="w-5 h-5 mr-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 8l7.89 5.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z"></path>
                        </svg>
                        <span class="font-medium text-sm">{{ $user->email }}</span>
                    </div>
                    <div class="flex items-center text-gray-600 bg-gray-50 p-3 rounded-xl">
                        <svg class="w-5 h-5 mr-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z"></path>
                        </svg>
                        <span class="font-medium text-sm">{{ $user->phone }}</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Wallet Card -->
        <div class="card p-0 overflow-hidden">
            <div class="bg-green-500/10 px-8 py-6 border-b border-green-500/20 flex items-center justify-between">
                <h3 class="text-xl font-black text-green-600 tracking-tight">Wallet Balance</h3>
                <svg class="w-6 h-6 text-green-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                </svg>
            </div>
            <div class="p-8">
                <div class="text-4xl font-black text-green-600">₦{{ number_format($user->wallet->balance ?? 0, 2) }}</div>
                <p class="text-sm font-medium text-gray-500 mt-2">Available for withdrawal or ride payments.</p>
            </div>
        </div>

    </div>

    <!-- Details Column -->
    <div class="lg:col-span-2 space-y-8">

        <!-- Recent Rides -->
        <div class="card p-0 overflow-hidden">
            <div class="px-8 py-6 border-b border-gray-100 flex items-center justify-between">
                <h3 class="text-xl font-black text-secondary tracking-tight">Recent Rides</h3>
                <span class="bg-gray-100 text-gray-500 px-3 py-1 rounded-full text-xs font-bold">{{ count($user->rides ?? []) }} Total</span>
            </div>
            <div class="p-8">
                @if(isset($user->rides) && count($user->rides) > 0)
                <div class="space-y-4">
                    @foreach($user->rides->take(5) as $ride)
                    <div class="flex items-center justify-between p-4 bg-gray-50 rounded-[15px]">
                        <div class="flex items-center space-x-4">
                            <div class="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center text-primary">
                                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 7h8m0 0v8m0-8l-8 8-4-4-6 6"></path>
                                </svg>
                            </div>
                            <div>
                                <div class="font-bold text-secondary text-sm">Ride #{{ substr($ride->id, 0, 8) }}</div>
                                <div class="text-xs text-gray-500 font-medium mt-1">{{ $ride->created_at->diffForHumans() }}</div>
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
                    <div class="text-4xl mb-4">🚗</div>
                    <div class="text-gray-400 font-medium">No rides recorded for this user.</div>
                </div>
                @endif
            </div>
        </div>

        <!-- Recent Transactions -->
        <div class="card p-0 overflow-hidden">
            <div class="px-8 py-6 border-b border-gray-100 flex items-center justify-between">
                <h3 class="text-xl font-black text-secondary tracking-tight">Transaction History</h3>
                <span class="bg-gray-100 text-gray-500 px-3 py-1 rounded-full text-xs font-bold">{{ count($user->transactions ?? []) }} Total</span>
            </div>
            <div class="p-8">
                @if(isset($user->transactions) && count($user->transactions) > 0)
                <div class="space-y-4">
                    @foreach($user->transactions->take(5) as $tx)
                    <div class="flex items-center justify-between p-4 bg-gray-50 rounded-[15px]">
                        <div class="flex items-center space-x-4">
                            <div class="w-10 h-10 rounded-full {{ $tx->type === 'deposit' ? 'bg-green-500/10 text-green-500' : 'bg-red-500/10 text-red-500' }} flex items-center justify-center">
                                @if($tx->type === 'deposit')
                                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 14l-7 7m0 0l-7-7m7 7V3"></path>
                                </svg>
                                @else
                                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 10l7-7m0 0l7 7m-7-7v18"></path>
                                </svg>
                                @endif
                            </div>
                            <div>
                                <div class="font-bold text-secondary text-sm uppercase">{{ $tx->type }}</div>
                                <div class="text-xs text-gray-500 font-medium mt-1">{{ $tx->created_at->format('M d, Y') }}</div>
                            </div>
                        </div>
                        <div class="text-right">
                            <div class="font-black {{ $tx->type === 'deposit' ? 'text-green-600' : 'text-secondary' }}">
                                {{ $tx->type === 'deposit' ? '+' : '-' }}₦{{ number_format($tx->amount, 2) }}
                            </div>
                            <div class="text-[10px] font-bold text-green-500 uppercase tracking-widest mt-1">{{ $tx->status }}</div>
                        </div>
                    </div>
                    @endforeach
                </div>
                @else
                <div class="text-center py-10">
                    <div class="text-4xl mb-4">💳</div>
                    <div class="text-gray-400 font-medium">No transactions found in wallet.</div>
                </div>
                @endif
            </div>
        </div>

    </div>
</div>
@endsection