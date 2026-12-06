@extends('layouts.admin')

@section('content')
<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">Platform Insights</h1>
        <p class="text-gray-500 font-medium">Real-time status of the METRO DROP ecosystem</p>
    </div>
    <div>
        <span class="bg-primary/10 text-primary px-4 py-2 rounded-[15px] font-bold text-sm">Last updated: Just now</span>
    </div>
</div>

<!-- Stats Grid -->
<div class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-4 gap-6 mb-10">
    <!-- Stat Card 1 -->
    <div class="card flex flex-col">
        <div class="flex items-center justify-between mb-4">
            <span class="text-xs font-bold text-gray-400 uppercase tracking-wider">Total Users</span>
            <div class="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center text-primary">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z"></path>
                </svg>
            </div>
        </div>
        <div class="text-2xl font-black text-secondary mt-auto">{{ number_format($stats['total_users']) }}</div>
    </div>

    <!-- Stat Card 2 -->
    <div class="card flex flex-col">
        <div class="flex items-center justify-between mb-4">
            <span class="text-xs font-bold text-gray-400 uppercase tracking-wider">Active Drivers</span>
            <div class="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center text-primary">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 14v3m4-3v3m4-3v3M3 21h18M3 10h18M3 7l9-4 9 4M4 10h16v11H4V10z"></path>
                </svg>
            </div>
        </div>
        <div class="text-2xl font-black text-secondary mt-auto">{{ number_format($stats['total_drivers']) }}</div>
    </div>

    <!-- Stat Card 3 -->
    <div class="card flex flex-col">
        <div class="flex items-center justify-between mb-4">
            <span class="text-xs font-bold text-gray-400 uppercase tracking-wider">Total Rides</span>
            <div class="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center text-primary">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 20l-5.447-2.724A1 1 0 013 16.382V5.618a1 1 0 011.447-.894L9 7m0 13l6-3m-6 3V7m6 10l4.553 2.276A1 1 0 0021 18.382V7.618a1 1 0 00-.553-.894L15 4m0 13V4m0 0L9 7"></path>
                </svg>
            </div>
        </div>
        <div class="text-2xl font-black text-secondary mt-auto">{{ number_format($stats['total_rides']) }}</div>
    </div>

    <!-- Stat Card 4 -->
    <div class="card flex flex-col">
        <div class="flex items-center justify-between mb-4">
            <span class="text-xs font-bold text-gray-400 uppercase tracking-wider">System Revenue</span>
            <div class="w-10 h-10 rounded-full bg-green-500/10 flex items-center justify-center text-green-500">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
                </svg>
            </div>
        </div>
        <div class="text-2xl font-black text-green-500 mt-auto">₦{{ number_format($stats['ecosystem_balance'], 2) }}</div>
    </div>
</div>

<div class="grid grid-cols-1 lg:grid-cols-3 gap-8">
    <!-- Monitor Recent Rides -->
    <div class="card lg:col-span-2">
        <div class="flex justify-between items-center mb-8">
            <h3 class="text-2xl font-black text-secondary tracking-tight">Monitor Recent Rides</h3>
            <a href="#" class="text-primary font-bold text-sm hover:underline">View All</a>
        </div>
        <div class="overflow-x-auto">
            <table class="w-full text-left whitespace-nowrap">
                <thead>
                    <tr class="text-xs font-bold text-gray-400 uppercase tracking-wider border-b border-gray-100">
                        <th class="pb-4 pr-6">Ride ID</th>
                        <th class="pb-4 pr-6">Rider</th>
                        <th class="pb-4 pr-6">Driver</th>
                        <th class="pb-4 pr-6">Fare</th>
                        <th class="pb-4 text-right">Status</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-gray-50">
                    @foreach($recentRides as $ride)
                    <tr class="hover:bg-gray-50 transition">
                        <td class="py-4 pr-6">
                            <span class="font-mono text-gray-500 font-medium bg-gray-100 px-2 py-1 rounded-md text-sm">#{{ substr($ride->id, 0, 8) }}</span>
                        </td>
                        <td class="py-4 pr-6 font-semibold text-secondary">{{ $ride->rider->name ?? 'User' }}</td>
                        <td class="py-4 pr-6">
                            @if($ride->driver)
                            <span class="font-semibold text-secondary">{{ $ride->driver->name }}</span>
                            @else
                            <span class="text-gray-400 italic font-medium">Assigning...</span>
                            @endif
                        </td>
                        <td class="py-4 pr-6 font-bold text-secondary">₦{{ number_format($ride->fare, 2) }}</td>
                        <td class="py-4 text-right">
                            @if($ride->status === 'completed')
                            <span class="bg-green-500/10 text-green-600 px-3 py-1.5 rounded-[15px] text-xs font-black tracking-wide uppercase">{{ $ride->status }}</span>
                            @elseif($ride->status === 'cancelled')
                            <span class="bg-red-500/10 text-red-600 px-3 py-1.5 rounded-[15px] text-xs font-black tracking-wide uppercase">{{ $ride->status }}</span>
                            @elseif($ride->status === 'ongoing')
                            <span class="bg-primary/10 text-primary px-3 py-1.5 rounded-[15px] text-xs font-black tracking-wide uppercase">{{ $ride->status }}</span>
                            @else
                            <span class="bg-gray-100 text-gray-600 px-3 py-1.5 rounded-[15px] text-xs font-black tracking-wide uppercase">{{ $ride->status }}</span>
                            @endif
                        </td>
                    </tr>
                    @endforeach
                    @if($recentRides->isEmpty())
                    <tr>
                        <td colspan="5" class="py-8 text-center text-gray-400 font-medium">No recent rides found.</td>
                    </tr>
                    @endif
                </tbody>
            </table>
        </div>
    </div>

    <!-- New User Registrations -->
    <div class="card flex flex-col">
        <div class="flex justify-between items-center mb-8">
            <h3 class="text-xl font-black text-secondary tracking-tight">New Users</h3>
        </div>
        <div class="space-y-6 flex-1">
            @foreach($recentUsers as $user)
            <div class="flex items-center justify-between group">
                <div class="flex items-center space-x-4">
                    <div class="w-10 h-10 rounded-full bg-gray-100 flex items-center justify-center text-secondary font-black text-sm">
                        {{ strtoupper(substr($user->name, 0, 1)) }}
                    </div>
                    <div>
                        <div class="font-bold text-secondary">{{ $user->name }}</div>
                        <div class="text-xs font-medium text-gray-400 mt-0.5">
                            <span class="uppercase tracking-wider">{{ $user->user_type }}</span> • {{ $user->created_at->diffForHumans() }}
                        </div>
                    </div>
                </div>
                <div>
                    <span class="bg-green-500/10 text-green-600 px-2 py-1 rounded-md text-[10px] font-black tracking-widest uppercase">Active</span>
                </div>
            </div>
            @endforeach
            @if($recentUsers->isEmpty())
            <div class="text-center text-gray-400 py-4 font-medium text-sm">No new users.</div>
            @endif
        </div>
        <a href="{{ route('admin.riders.index') }}" class="mt-6 block text-center w-full bg-light text-secondary py-3 rounded-[15px] font-bold text-sm hover:bg-gray-200 transition">View All Users</a>
    </div>
</div>
@endsection