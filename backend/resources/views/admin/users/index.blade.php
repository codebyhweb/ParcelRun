@extends('layouts.admin')

@section('content')
<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">User Management</h1>
        <p class="text-gray-500 font-medium">View and manage all registered accounts</p>
    </div>
</div>

<div class="mb-6 bg-white rounded-[20px] p-4 shadow-sm border border-gray-50">
    <form action="{{ route('admin.users.index') }}" method="GET" class="flex flex-col md:flex-row items-center gap-4">
        <div class="relative flex-1 w-full">
            <div class="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path></svg>
            </div>
            <input type="text" name="search" value="{{ request('search') }}" placeholder="Search users by name, email, or phone..." class="w-full pl-11 pr-4 py-3 bg-gray-50 border border-gray-100 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-sm font-medium text-secondary transition">
        </div>
        <div class="flex items-center gap-4 w-full md:w-auto">
            <select name="status" class="bg-gray-50 border border-gray-100 px-4 py-3 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-sm font-medium text-secondary transition appearance-none">
                <option value="">All Statuses</option>
                <option value="active" {{ request('status') == 'active' ? 'selected' : '' }}>Active</option>
                <option value="inactive" {{ request('status') == 'inactive' ? 'selected' : '' }}>Inactive</option>
                <option value="suspended" {{ request('status') == 'suspended' ? 'selected' : '' }}>Suspended</option>
                <option value="deleted" {{ request('status') == 'deleted' ? 'selected' : '' }}>Deleted</option>
            </select>
            <select name="type" class="bg-gray-50 border border-gray-100 px-4 py-3 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-sm font-medium text-secondary transition appearance-none">
                <option value="">All Roles</option>
                <option value="rider" {{ request('type') == 'rider' ? 'selected' : '' }}>Riders</option>
                <option value="driver" {{ request('type') == 'driver' ? 'selected' : '' }}>Drivers</option>
                <option value="admin" {{ request('type') == 'admin' ? 'selected' : '' }}>Admins</option>
            </select>
            <button type="submit" class="bg-primary text-white px-6 py-3 rounded-[15px] font-bold text-sm shadow-md shadow-orange-500/20 hover:-translate-y-0.5 transition whitespace-nowrap">Filter</button>
            @if(request()->hasAny(['search', 'status', 'type']))
                <a href="{{ route('admin.users.index') }}" class="bg-gray-100 text-gray-500 hover:bg-gray-200 px-4 py-3 rounded-[15px] font-bold text-sm transition">Clear</a>
            @endif
        </div>
    </form>
</div>

<div class="card">
    <div class="flex items-center justify-between mb-6">
        <h3 class="text-xl font-black text-secondary tracking-tight">All Users</h3>
        <a href="{{ route('admin.users.create') }}" class="bg-primary text-white px-4 py-2 rounded-[12px] font-bold text-xs shadow-md shadow-orange-500/20 hover:-translate-y-0.5 transition flex items-center space-x-1">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"></path></svg>
            <span>Add User</span>
        </a>
    </div>
    <div class="overflow-x-auto">
        <table class="w-full text-left whitespace-nowrap">
            <thead>
                <tr class="text-xs font-bold text-gray-400 uppercase tracking-wider border-b border-gray-100">
                    <th class="px-0 py-4 text-left text-[11px] font-black text-gray-400 uppercase tracking-wider">User</th>
                    <th class="px-0 py-4 text-left text-[11px] font-black text-gray-400 uppercase tracking-wider">Phone</th>
                    <th class="px-0 py-4 text-left text-[11px] font-black text-gray-400 uppercase tracking-wider">Status</th>
                    <th class="px-0 py-4 text-left text-[11px] font-black text-gray-400 uppercase tracking-wider">Joined</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-50">
                @foreach($users as $user)
                @php $showUrl = route('admin.users.show', $user->id); @endphp
                <tr class="hover:bg-gray-50 transition group cursor-pointer" onclick="window.location='{{ $showUrl }}'">
                    <td class="py-5 pr-6">
                        <div class="flex items-center space-x-3">
                            <div class="w-10 h-10 rounded-[12px] bg-secondary text-white flex items-center justify-center font-black text-sm shadow-md group-hover:bg-primary transition">
                                {{ strtoupper(substr($user->name, 0, 2)) }}
                            </div>
                            <div>
                                <div class="font-bold text-secondary text-sm group-hover:text-primary transition">{{ $user->name }}</div>
                                <div class="text-[10px] font-bold text-gray-400 uppercase tracking-widest mt-0.5">{{ $user->user_type }}</div>
                            </div>
                        </div>
                    </td>
                    <td class="py-5 pr-6">
                        <span class="text-sm text-gray-500 font-medium">{{ $user->phone }}</span>
                    </td>
                    <td class="py-5 pr-6">
                        @if($user->status === 'active')
                        <span class="bg-green-500/10 text-green-600 px-3 py-1.5 rounded-[15px] text-xs font-black tracking-wide uppercase">Active</span>
                        @elseif($user->status === 'inactive')
                        <span class="bg-gray-100 text-gray-600 px-3 py-1.5 rounded-[15px] text-xs font-black tracking-wide uppercase">Inactive</span>
                        @elseif($user->status === 'suspended')
                        <span class="bg-orange-500/10 text-orange-600 px-3 py-1.5 rounded-[15px] text-xs font-black tracking-wide uppercase">Suspended</span>
                        @else
                        <span class="bg-red-500/10 text-red-600 px-3 py-1.5 rounded-[15px] text-xs font-black tracking-wide uppercase">Deleted</span>
                        @endif
                    </td>
                    <td class="py-5 pr-6">
                        <span class="text-sm text-gray-500 font-medium">{{ $user->created_at->format('M d, Y') }}</span>
                    </td>
                </tr>
                @endforeach
                @if($users->isEmpty())
                <tr>
                    <td colspan="6" class="py-10 text-center text-gray-400 font-medium">No users found.</td>
                </tr>
                @endif
            </tbody>
        </table>
    </div>

    @if($users->hasPages())
    <div class="mt-8 border-t border-gray-100 pt-6 flex flex-col md:flex-row justify-between items-center gap-4">
        <div class="text-sm text-gray-500 font-medium text-center md:text-left">
            Showing <span class="font-black text-secondary">{{ $users->firstItem() ?? 0 }}</span> to <span class="font-black text-secondary">{{ $users->lastItem() ?? 0 }}</span> of <span class="font-black text-secondary">{{ $users->total() }}</span> results
        </div>
        <div class="flex space-x-2">
            @if ($users->onFirstPage())
                <span class="px-5 py-2.5 rounded-[12px] bg-gray-50 text-gray-400 font-bold text-sm cursor-not-allowed">Previous</span>
            @else
                <a href="{{ $users->previousPageUrl() }}" class="px-5 py-2.5 rounded-[12px] bg-white border border-gray-200 text-secondary font-bold text-sm hover:border-primary hover:text-primary transition shadow-sm">Previous</a>
            @endif

            @if ($users->hasMorePages())
                <a href="{{ $users->nextPageUrl() }}" class="px-5 py-2.5 rounded-[12px] bg-white border border-gray-200 text-secondary font-bold text-sm hover:border-primary hover:text-primary transition shadow-sm">Next</a>
            @else
                <span class="px-5 py-2.5 rounded-[12px] bg-gray-50 text-gray-400 font-bold text-sm cursor-not-allowed">Next</span>
            @endif
        </div>
    </div>
    @endif
</div>
@endsection