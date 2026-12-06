@extends('layouts.admin')

@section('content')
<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">Edit Rider</h1>
        <p class="text-gray-500 font-medium">Update account details for {{ $rider->name }}.</p>
    </div>
</div>

@if ($errors->any())
<div class="bg-red-50 text-red-600 p-4 rounded-[15px] mb-6 border border-red-100 max-w-5xl">
    <ul class="list-disc list-inside text-sm font-medium">
        @foreach ($errors->all() as $error)
        <li>{{ $error }}</li>
        @endforeach
    </ul>
</div>
@endif

<form action="{{ route('admin.riders.update', $rider) }}" method="POST" class="max-w-5xl">
    @csrf
    @method('PUT')

    <div class="grid grid-cols-1 lg:grid-cols-12 gap-8">

        <!-- Left Column: Main Details (Col 8) -->
        <div class="lg:col-span-8 space-y-8">
            <div class="card p-0 overflow-hidden">
                <div class="bg-secondary/5 px-8 py-6 border-b border-gray-100 flex items-center justify-between">
                    <h3 class="text-xl font-black text-secondary tracking-tight">Account Details</h3>
                    <span class="bg-gray-100 text-gray-500 px-3 py-1 rounded-full text-xs font-bold font-mono">{{ substr($rider->id, 0, 8) }}</span>
                </div>

                <div class="p-8 space-y-6">
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">First Name</label>
                            <input type="text" name="first_name" value="{{ old('first_name', $rider->first_name) }}" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition" placeholder="e.g. John">
                        </div>

                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Last Name</label>
                            <input type="text" name="last_name" value="{{ old('last_name', $rider->last_name) }}" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition" placeholder="e.g. Doe">
                        </div>
                    </div>

                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Phone Number</label>
                            <input type="tel" name="phone" value="{{ old('phone', $rider->phone) }}" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition" placeholder="e.g. +2348012345678">
                        </div>

                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Email Address</label>
                            <input type="email" name="email" value="{{ old('email', $rider->email) }}" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition" placeholder="e.g. john@example.com">
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Right Column: Settings & Actions (Col 4) -->
        <div class="lg:col-span-4 space-y-8">
            <div class="card p-0 overflow-hidden">
                <div class="bg-secondary/5 px-6 py-5 border-b border-gray-100">
                    <h3 class="text-lg font-black text-secondary tracking-tight">Security & Status</h3>
                </div>

                <div class="p-6 space-y-6">
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Account Status</label>
                        <div class="relative">
                            <select name="status" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 font-medium transition appearance-none {{ old('status', $rider->status) === 'active' ? 'text-green-600' : 'text-red-600' }}">
                                <option value="active" {{ old('status', $rider->status) == 'active' ? 'selected' : '' }}>Active</option>
                                <option value="inactive" {{ old('status', $rider->status) == 'inactive' ? 'selected' : '' }}>Inactive</option>
                                <option value="suspended" {{ old('status', $rider->status) == 'suspended' ? 'selected' : '' }}>Suspended</option>
                                <option value="deleted" {{ old('status', $rider->status) == 'deleted' ? 'selected' : '' }}>Deleted</option>
                            </select>
                            <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center px-5 text-gray-500">
                                <svg class="fill-current h-4 w-4" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">
                                    <path d="M9.293 12.95l.707.707L15.657 8l-1.414-1.414L10 10.828 5.757 6.586 4.343 8z" />
                                </svg>
                            </div>
                        </div>
                    </div>

                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">User Role</label>
                        <div class="relative">
                            <select name="user_type" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition appearance-none">
                                <option value="rider" {{ old('user_type', $rider->user_type) == 'rider' ? 'selected' : '' }}>Rider</option>
                                <option value="driver" {{ old('user_type', $rider->user_type) == 'driver' ? 'selected' : '' }}>Driver</option>
                                <option value="admin" {{ old('user_type', $rider->user_type) == 'admin' ? 'selected' : '' }}>Admin</option>
                            </select>
                            <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center px-5 text-gray-500">
                                <svg class="fill-current h-4 w-4" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">
                                    <path d="M9.293 12.95l.707.707L15.657 8l-1.414-1.414L10 10.828 5.757 6.586 4.343 8z" />
                                </svg>
                            </div>
                        </div>
                    </div>

                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Change Password</label>
                        <input type="password" name="password" class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition text-sm" placeholder="Leave blank to keep">
                    </div>

                    <div class="pt-4 border-t border-gray-100">
                        <button type="submit" class="w-full bg-primary text-white px-8 py-4 rounded-[15px] font-black shadow-lg shadow-orange-500/30 hover:-translate-y-0.5 transition flex items-center justify-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7H5a2 2 0 00-2 2v9a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-3m-1 4l-3 3m0 0l-3-3m3 3V4"></path>
                            </svg>
                            <span>Save Changes</span>
                        </button>
                    </div>
                </div>
            </div>
        </div>

    </div>
</form>
@endsection