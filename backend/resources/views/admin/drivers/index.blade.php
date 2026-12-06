@extends('layouts.admin')

@section('content')
<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">Driver Verification</h1>
        <p class="text-gray-500 font-medium">Review and approve driver applications</p>
    </div>
    <div class="flex items-center space-x-3">
        <button class="bg-white border-2 border-primary text-primary px-6 py-2.5 rounded-[15px] font-bold text-sm shadow-sm hover:bg-primary hover:text-white transition flex items-center space-x-2">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 4a1 1 0 011-1h16a1 1 0 011 1v2.586a1 1 0 01-.293.707l-6.414 6.414a1 1 0 00-.293.707V17l-4 4v-6.586a1 1 0 00-.293-.707L3.293 7.293A1 1 0 013 6.586V4z"></path></svg>
            <span>Filter</span>
        </button>
        <a href="{{ route('admin.drivers.create') }}" class="bg-primary text-white px-6 py-2.5 rounded-[15px] font-bold text-sm shadow-lg shadow-orange-500/30 hover:-translate-y-0.5 transition flex items-center space-x-2">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"></path></svg>
            <span>Add Driver</span>
        </a>
    </div>
</div>

<div class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-6">
    @foreach($drivers as $driver)
    @php $showUrl = route('admin.drivers.show', $driver->id); @endphp
    <div class="card flex flex-col hover:-translate-y-1 transition duration-300 cursor-pointer group" onclick="window.location='{{ $showUrl }}'">
        <div class="flex justify-between items-start mb-6">
            <div class="flex items-center space-x-4">
                <div class="w-12 h-12 rounded-full bg-gray-100 flex items-center justify-center text-secondary font-black text-lg">
                    {{ strtoupper(substr($driver->user->name ?? 'U', 0, 1)) }}
                </div>
                <div>
                    <div class="font-black text-secondary text-lg">{{ $driver->user->name ?? 'Unknown User' }}</div>
                    <div class="text-sm font-medium text-gray-500">{{ $driver->user->email ?? '' }}</div>
                </div>
            </div>
            
            @if($driver->status === 'active' || $driver->status === 'verified')
                <span class="bg-green-50 text-green-600 px-3 py-1.5 rounded-[15px] text-[10px] font-black tracking-widest uppercase">Active</span>
            @elseif($driver->status === 'pending')
                <span class="bg-orange-50 text-orange-600 px-3 py-1.5 rounded-[15px] text-[10px] font-black tracking-widest uppercase">Pending</span>
            @else
                <span class="bg-gray-100 text-gray-600 px-3 py-1.5 rounded-[15px] text-[10px] font-black tracking-widest uppercase">{{ $driver->status }}</span>
            @endif
        </div>

        <div class="bg-gray-50 rounded-[20px] p-5 mb-6 border border-gray-100 flex-1">
            <div class="text-[10px] text-primary font-black uppercase tracking-widest mb-4">Vehicle Assets</div>
            <div class="space-y-3">
                <div class="flex justify-between items-center text-sm">
                    <span class="text-gray-500 font-medium">Model</span>
                    <span class="font-bold text-secondary">{{ $driver->vehicle_model }}</span>
                </div>
                <div class="flex justify-between items-center text-sm">
                    <span class="text-gray-500 font-medium">Color</span>
                    <span class="font-bold text-secondary">{{ $driver->vehicle_color }}</span>
                </div>
                <div class="flex justify-between items-center text-sm">
                    <span class="text-gray-500 font-medium">Plate Number</span>
                    <span class="font-mono font-bold text-secondary bg-white px-2 py-0.5 rounded border border-gray-200 shadow-sm">{{ $driver->license_plate }}</span>
                </div>
            </div>
        </div>

        @if(!$driver->is_verified)
        <div class="flex items-center space-x-3 mt-auto">
            <form action="{{ route('admin.drivers.approve', $driver->id) }}" method="POST" class="flex-1" onclick="event.stopPropagation();">
                @csrf
                <button type="submit" class="w-full bg-primary text-white px-4 py-3 rounded-[15px] font-bold text-sm hover:bg-orange-600 transition shadow-lg shadow-orange-500/20">Approve</button>
            </form>
            <button onclick="event.stopPropagation();" class="flex-1 bg-white border border-gray-200 text-gray-600 hover:bg-gray-50 px-4 py-3 rounded-[15px] font-bold text-sm transition">Reject</button>
        </div>
        @else
        <div class="mt-auto text-center border border-dashed border-gray-200 rounded-[15px] py-3 text-xs font-bold text-gray-400 bg-gray-50">
            <svg class="w-4 h-4 inline-block mr-1 text-green-500" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path></svg>
            VERIFIED ON {{ $driver->updated_at->format('M d, Y') }}
        </div>
        @endif
    </div>
    @endforeach
</div>

@if($drivers->isEmpty())
<div class="card text-center py-20 flex flex-col items-center justify-center">
    <div class="text-6xl mb-6">🚜</div>
    <div class="text-2xl font-black text-secondary mb-2">No Driver Applications Found</div>
    <p class="text-gray-500 font-medium">All clear for now! New applications will appear here.</p>
</div>
@endif

@if($drivers->hasPages())
<div class="mt-8 border-t border-gray-100 pt-6">
    {{ $drivers->links() }}
</div>
@endif
@endsection
