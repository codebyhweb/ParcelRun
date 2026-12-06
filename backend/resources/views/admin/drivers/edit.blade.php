@extends('layouts.admin')

@section('content')
<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <a href="{{ route('admin.drivers.index') }}" class="text-gray-500 hover:text-primary transition font-bold text-sm flex items-center space-x-1 mb-2">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path></svg>
            <span>Back to Drivers</span>
        </a>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">Edit Driver</h1>
        <p class="text-gray-500 font-medium">Update account and vehicle details for {{ $driver->user->name }}.</p>
    </div>
</div>

<form action="{{ route('admin.drivers.update', $driver) }}" method="POST" enctype="multipart/form-data" class="max-w-5xl">
    @csrf
    @method('PUT')
    
    @if ($errors->any())
        <div class="mb-6 bg-red-50 text-red-600 p-4 rounded-[15px] font-medium text-sm">
            <ul class="list-disc pl-5">
                @foreach ($errors->all() as $error)
                    <li>{{ $error }}</li>
                @endforeach
            </ul>
        </div>
    @endif

    <div class="grid grid-cols-1 lg:grid-cols-12 gap-8">
        
        <!-- Left Column: Main Details (Col 8) -->
        <div class="lg:col-span-8 space-y-8">
        
        <div class="card p-0 overflow-hidden">
            <div class="bg-secondary/5 px-8 py-6 border-b border-gray-100 flex items-center justify-between">
                <h3 class="text-xl font-black text-secondary tracking-tight">Identity Details</h3>
                <span class="bg-gray-100 text-gray-500 px-3 py-1 rounded-full text-xs font-bold font-mono">{{ substr($driver->id, 0, 8) }}</span>
            </div>
            
            <div class="p-8 space-y-6">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">First Name</label>
                        <input type="text" name="first_name" value="{{ old('first_name', $driver->user->first_name) }}" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    </div>

                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Last Name</label>
                        <input type="text" name="last_name" value="{{ old('last_name', $driver->user->last_name) }}" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    </div>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Phone Number</label>
                        <input type="tel" name="phone" value="{{ old('phone', $driver->user->phone) }}" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Email Address</label>
                        <input type="email" name="email" value="{{ old('email', $driver->user->email) }}" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    </div>
                </div>

                <div>
                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Date of Birth</label>
                    <input type="date" name="date_of_birth" value="{{ old('date_of_birth', optional($driver->user->date_of_birth)->format('Y-m-d') ?? $driver->user->date_of_birth) }}" required class="w-full md:w-1/2 bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                </div>
            </div>
        </div>

        <div class="card p-0 overflow-hidden">
            <div class="bg-secondary/5 px-8 py-6 border-b border-gray-100 flex items-center justify-between">
                <h3 class="text-xl font-black text-secondary tracking-tight">Vehicle & Status</h3>
            </div>
            
            <div class="p-8 space-y-6">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Vehicle Make/Model</label>
                        <input type="text" name="vehicle_model" value="{{ old('vehicle_model', $driver->vehicle_model) }}" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    </div>

                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Vehicle Color</label>
                        <input type="text" name="vehicle_color" value="{{ old('vehicle_color', $driver->vehicle_color) }}" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    </div>
                </div>
                
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">License Plate</label>
                        <input type="text" name="license_plate" value="{{ old('license_plate', $driver->license_plate) }}" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    </div>

                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Status</label>
                        <select name="status" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 font-medium transition appearance-none">
                            <option value="pending" {{ old('status', $driver->status) == 'pending' ? 'selected' : '' }}>Pending Verification</option>
                            <option value="active" {{ old('status', $driver->status) == 'active' || old('status', $driver->status) == 'verified' ? 'selected' : '' }}>Active / Verified</option>
                            <option value="inactive" {{ old('status', $driver->status) == 'inactive' ? 'selected' : '' }}>Inactive</option>
                            <option value="suspended" {{ old('status', $driver->status) == 'suspended' ? 'selected' : '' }}>Suspended</option>
                            <option value="deleted" {{ old('status', $driver->status) == 'deleted' ? 'selected' : '' }}>Deleted</option>
                        </select>
                    </div>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-3 gap-6 pt-4 border-t border-gray-100">
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Vehicle Year</label>
                        <input type="number" name="vehicle_year" value="{{ old('vehicle_year', $driver->vehicle_year) }}" required min="2008" class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Number of Doors</label>
                        <input type="number" name="vehicle_doors" value="{{ old('vehicle_doors', $driver->vehicle_doors ?? 4) }}" required min="4" class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                    </div>
                    <div class="flex items-center space-x-3 pt-6">
                        <input type="checkbox" name="has_ac" id="has_ac" value="1" {{ old('has_ac', $driver->has_ac) ? 'checked' : '' }} class="w-5 h-5 text-primary bg-gray-50 border-gray-200 rounded focus:ring-primary/20">
                        <label for="has_ac" class="text-sm font-bold text-secondary cursor-pointer">Has Working A/C</label>
                    </div>
                </div>
            </div>
        </div>

        <div class="card p-0 overflow-hidden">
            <div class="bg-secondary/5 px-8 py-6 border-b border-gray-100 flex items-center justify-between">
                <h3 class="text-xl font-black text-secondary tracking-tight">Documentation Uploads</h3>
                <p class="text-xs font-bold text-gray-500 uppercase tracking-wider mt-1">Upload to replace existing files</p>
            </div>
            <div class="p-8 space-y-6">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">National ID / Passport</label>
                        @if($driver->national_id_path)
                            <a href="{{ asset('storage/' . $driver->national_id_path) }}" target="_blank" class="text-xs font-bold text-primary hover:underline mb-2 block">View Current File</a>
                        @endif
                        <input type="file" name="national_id_path" class="w-full text-sm text-gray-500 file:mr-4 file:py-3 file:px-4 file:rounded-full file:border-0 file:text-sm file:font-semibold file:bg-primary/10 file:text-primary hover:file:bg-primary/20 transition cursor-pointer">
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">LASDRI Card (Lagos only)</label>
                        @if($driver->lasdri_card_path)
                            <a href="{{ asset('storage/' . $driver->lasdri_card_path) }}" target="_blank" class="text-xs font-bold text-primary hover:underline mb-2 block">View Current File</a>
                        @endif
                        <input type="file" name="lasdri_card_path" class="w-full text-sm text-gray-500 file:mr-4 file:py-3 file:px-4 file:rounded-full file:border-0 file:text-sm file:font-semibold file:bg-gray-100 file:text-secondary hover:file:bg-gray-200 transition cursor-pointer">
                    </div>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-2 gap-6 pt-4 border-t border-gray-100">
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Proof of Ownership</label>
                        @if($driver->proof_of_ownership_path)
                            <a href="{{ asset('storage/' . $driver->proof_of_ownership_path) }}" target="_blank" class="text-xs font-bold text-primary hover:underline mb-2 block">View Current File</a>
                        @endif
                        <input type="file" name="proof_of_ownership_path" class="w-full text-sm text-gray-500 file:mr-4 file:py-3 file:px-4 file:rounded-full file:border-0 file:text-sm file:font-semibold file:bg-gray-100 file:text-secondary hover:file:bg-gray-200 transition cursor-pointer">
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Comprehensive Insurance</label>
                        @if($driver->insurance_path)
                            <a href="{{ asset('storage/' . $driver->insurance_path) }}" target="_blank" class="text-xs font-bold text-primary hover:underline mb-2 block">View Current File</a>
                        @endif
                        <input type="file" name="insurance_path" class="w-full text-sm text-gray-500 file:mr-4 file:py-3 file:px-4 file:rounded-full file:border-0 file:text-sm file:font-semibold file:bg-gray-100 file:text-secondary hover:file:bg-gray-200 transition cursor-pointer">
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Roadworthiness Certificate</label>
                        @if($driver->roadworthiness_path)
                            <a href="{{ asset('storage/' . $driver->roadworthiness_path) }}" target="_blank" class="text-xs font-bold text-primary hover:underline mb-2 block">View Current File</a>
                        @endif
                        <input type="file" name="roadworthiness_path" class="w-full text-sm text-gray-500 file:mr-4 file:py-3 file:px-4 file:rounded-full file:border-0 file:text-sm file:font-semibold file:bg-gray-100 file:text-secondary hover:file:bg-gray-200 transition cursor-pointer">
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Hackney Permit</label>
                        @if($driver->hackney_permit_path)
                            <a href="{{ asset('storage/' . $driver->hackney_permit_path) }}" target="_blank" class="text-xs font-bold text-primary hover:underline mb-2 block">View Current File</a>
                        @endif
                        <input type="file" name="hackney_permit_path" class="w-full text-sm text-gray-500 file:mr-4 file:py-3 file:px-4 file:rounded-full file:border-0 file:text-sm file:font-semibold file:bg-gray-100 file:text-secondary hover:file:bg-gray-200 transition cursor-pointer">
                    </div>
                </div>
            </div>
        </div>

        </div>

        <!-- Right Column: Settings & Actions (Col 4) -->
        <div class="lg:col-span-4 space-y-8">
            <div class="card p-0 overflow-hidden">
                <div class="bg-secondary/5 px-6 py-5 border-b border-gray-100">
                    <h3 class="text-lg font-black text-secondary tracking-tight">Security & Vetting</h3>
                </div>
                <div class="p-6 space-y-6">
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">New Password (Optional)</label>
                        <input type="password" name="password" class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition" placeholder="Leave blank to keep current password">
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Background Check Status</label>
                        <div class="relative">
                            <select name="background_check_status" class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition appearance-none">
                                <option value="pending" {{ old('background_check_status', $driver->background_check_status) == 'pending' ? 'selected' : '' }}>Pending</option>
                                <option value="passed" {{ old('background_check_status', $driver->background_check_status) == 'passed' ? 'selected' : '' }}>Passed</option>
                                <option value="failed" {{ old('background_check_status', $driver->background_check_status) == 'failed' ? 'selected' : '' }}>Failed</option>
                            </select>
                            <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center px-5 text-gray-500">
                                <svg class="fill-current h-4 w-4" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20"><path d="M9.293 12.95l.707.707L15.657 8l-1.414-1.414L10 10.828 5.757 6.586 4.343 8z"/></svg>
                            </div>
                        </div>
                    </div>

                    <div class="pt-4 border-t border-gray-100">
                        <button type="submit" class="w-full bg-primary text-white px-8 py-4 rounded-[15px] font-black shadow-lg shadow-orange-500/30 hover:-translate-y-0.5 transition flex items-center justify-center space-x-2">
                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7H5a2 2 0 00-2 2v9a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-3m-1 4l-3 3m0 0l-3-3m3 3V4"></path></svg>
                            <span>Save Changes</span>
                        </button>
                    </div>
                </div>
            </div>
        </div>

    </div>
</form>
@endsection
