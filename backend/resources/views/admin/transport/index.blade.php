@extends('layouts.admin')

@section('content')
<div x-data="{ 
    companyModalOpen: false, 
    routeModalOpen: false, 
    activeCompanyId: null, 
    scheduleModalOpen: false, 
    activeRouteId: null, 
    activeRouteName: '' 
}">

<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">Transport Hub</h1>
        <p class="text-gray-500 font-medium">Manage companies, routes, and interstate logistics</p>
    </div>
    <div>
        <button @click="companyModalOpen = true" class="bg-primary text-white px-6 py-2.5 rounded-[15px] font-bold text-sm shadow-lg shadow-orange-500/30 hover:-translate-y-0.5 transition flex items-center space-x-2">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"></path></svg>
            <span>Add New Company</span>
        </button>
    </div>
</div>

<div class="space-y-8">
    @foreach($companies as $company)
    <div class="card p-0 overflow-hidden">
        <div class="bg-secondary/5 px-8 py-6 border-b border-gray-100 flex flex-col md:flex-row md:items-center justify-between gap-4">
            <div>
                <div class="text-2xl font-black text-secondary">{{ $company->name }}</div>
                <div class="text-sm font-medium text-gray-500 mt-1">{{ count($company->routes) }} Active Routes</div>
            </div>
            <div class="flex items-center space-x-3">
                <button @click="routeModalOpen = true; activeCompanyId = '{{ $company->id }}'" class="bg-white border-2 border-primary text-primary hover:bg-primary hover:text-white px-5 py-2.5 rounded-[15px] font-bold text-sm transition shadow-sm">Add Route</button>
                <form action="{{ route('admin.transport.company.destroy', $company) }}" method="POST" class="inline">
                    @csrf
                    @method('DELETE')
                    <button type="submit" class="bg-red-50 text-red-600 hover:bg-red-500 hover:text-white px-4 py-2.5 rounded-[15px] font-bold text-sm transition shadow-sm" onclick="return confirm('Are you sure you want to delete this company and all its routes?');">
                        <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path></svg>
                    </button>
                </form>
            </div>
        </div>
        
        <div class="p-8">
            <div class="overflow-x-auto">
                <table class="w-full text-left whitespace-nowrap">
                    <thead>
                        <tr class="text-xs font-bold text-gray-400 uppercase tracking-wider border-b border-gray-100">
                            <th class="pb-4 pr-6">Route / Destination</th>
                            <th class="pb-4 pr-6">Base Fare</th>
                            <th class="pb-4 pr-6">Schedules</th>
                            <th class="pb-4 text-right">Action</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-gray-50">
                        @foreach($company->routes as $route)
                        <tr class="hover:bg-gray-50 transition group">
                            <td class="py-5 pr-6">
                                <div class="flex items-center space-x-3 font-bold text-secondary">
                                    <span class="bg-gray-100 px-3 py-1.5 rounded-lg">{{ $route->from_location }}</span>
                                    <svg class="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 8l4 4m0 0l-4 4m4-4H3"></path></svg>
                                    <span class="bg-primary/10 text-primary px-3 py-1.5 rounded-lg">{{ $route->to_location }}</span>
                                </div>
                            </td>
                            <td class="py-5 pr-6">
                                <span class="font-mono font-black text-secondary text-lg">₦{{ number_format($route->base_price, 2) }}</span>
                            </td>
                            <td class="py-5 pr-6">
                                <span class="text-sm font-bold text-gray-500 bg-gray-100 px-3 py-1 rounded-full">{{ count($route->schedules) }} Departure(s)</span>
                            </td>
                            <td class="py-5 text-right space-x-2">
                                <button @click="scheduleModalOpen = true; activeRouteId = '{{ $route->id }}'; activeRouteName = '{{ $route->from_location }} to {{ $route->to_location }}'" class="bg-white border border-gray-200 text-gray-600 hover:border-gray-300 hover:bg-gray-50 px-4 py-2 rounded-[15px] text-xs font-bold transition shadow-sm">Manage Schedules</button>
                                <form action="{{ route('admin.transport.route.destroy', $route) }}" method="POST" class="inline">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="bg-red-50 text-red-600 hover:bg-red-500 hover:text-white px-3 py-2 rounded-[15px] transition shadow-sm" onclick="return confirm('Are you sure you want to delete this route?');">
                                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path></svg>
                                    </button>
                                </form>
                            </td>
                        </tr>
                        @endforeach
                        
                        @if($company->routes->isEmpty())
                        <tr>
                            <td colspan="4" class="py-10 text-center text-gray-400 font-medium">No routes established for this company yet.</td>
                        </tr>
                        @endif
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    @endforeach

    @if($companies->isEmpty())
    <div class="card text-center py-20 flex flex-col items-center justify-center">
        <div class="text-6xl mb-6">🚌</div>
        <div class="text-2xl font-black text-secondary mb-2">No Transport Partners</div>
        <p class="text-gray-500 font-medium">Registration pending for third-party logistics companies.</p>
    </div>
    @endif
</div>

<!-- Add Company Modal -->
<div x-show="companyModalOpen" class="fixed inset-0 bg-secondary/80 backdrop-blur-sm z-50 flex items-center justify-center" style="display: none;">
    <div @click.away="companyModalOpen = false" class="bg-white w-full max-w-md rounded-[24px] p-8 m-4 shadow-2xl">
        <div class="flex justify-between items-center mb-6">
            <h3 class="text-2xl font-black text-secondary tracking-tight">Add Company</h3>
            <button @click="companyModalOpen = false" class="text-gray-400 hover:text-gray-600 transition"><svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg></button>
        </div>
        <form action="{{ route('admin.transport.company.store') }}" method="POST">
            @csrf
            <div class="mb-6">
                <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Company Name</label>
                <input type="text" name="name" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition" placeholder="e.g. God is Good Motors">
            </div>
            <button type="submit" class="w-full bg-primary text-white font-bold py-4 rounded-[15px] hover:bg-orange-600 transition shadow-lg shadow-orange-500/30">Register Company</button>
        </form>
    </div>
</div>

<!-- Add Route Modal -->
<div x-show="routeModalOpen" class="fixed inset-0 bg-secondary/80 backdrop-blur-sm z-50 flex items-center justify-center" style="display: none;">
    <div @click.away="routeModalOpen = false" class="bg-white w-full max-w-lg rounded-[24px] p-8 m-4 shadow-2xl">
        <div class="flex justify-between items-center mb-6">
            <h3 class="text-2xl font-black text-secondary tracking-tight">Add Route</h3>
            <button @click="routeModalOpen = false" class="text-gray-400 hover:text-gray-600 transition"><svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg></button>
        </div>
        <form :action="'/admin/transport/company/' + activeCompanyId + '/route'" method="POST">
            @csrf
            <div class="space-y-5 mb-8">
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">From</label>
                        <input type="text" name="from_location" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition" placeholder="e.g. Lagos">
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">To</label>
                        <input type="text" name="to_location" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition" placeholder="e.g. Abuja">
                    </div>
                </div>
                <div>
                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Base Fare (₦)</label>
                    <input type="number" name="base_price" required class="w-full bg-gray-50 border border-gray-100 px-5 py-4 rounded-[15px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition" placeholder="e.g. 15000">
                </div>
            </div>
            <button type="submit" class="w-full bg-primary text-white font-bold py-4 rounded-[15px] hover:bg-orange-600 transition shadow-lg shadow-orange-500/30">Establish Route</button>
        </form>
    </div>
</div>

<!-- Manage Schedules Modal -->
<div x-show="scheduleModalOpen" class="fixed inset-0 bg-secondary/80 backdrop-blur-sm z-50 flex items-center justify-center" style="display: none;">
    <div @click.away="scheduleModalOpen = false" class="bg-white w-full max-w-lg rounded-[24px] p-8 m-4 shadow-2xl">
        <div class="flex justify-between items-center mb-2">
            <h3 class="text-2xl font-black text-secondary tracking-tight">Schedules</h3>
            <button @click="scheduleModalOpen = false" class="text-gray-400 hover:text-gray-600 transition"><svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg></button>
        </div>
        <p class="text-gray-500 font-medium mb-6" x-text="'Managing departures for ' + activeRouteName"></p>
        
        <form :action="'/admin/transport/route/' + activeRouteId + '/schedule'" method="POST" class="bg-gray-50 p-5 rounded-[15px] border border-gray-100 mb-6">
            @csrf
            <div class="flex flex-col md:flex-row items-end gap-4">
                <div class="flex-1 w-full">
                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Departure Time</label>
                    <input type="datetime-local" name="departure_time" required class="w-full bg-white border border-gray-200 px-4 py-3 rounded-[12px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition">
                </div>
                <div class="w-full md:w-32">
                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Seats</label>
                    <input type="number" name="available_seats" required class="w-full bg-white border border-gray-200 px-4 py-3 rounded-[12px] focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 text-secondary font-medium transition" placeholder="e.g. 14">
                </div>
                <button type="submit" class="w-full md:w-auto bg-primary text-white font-bold px-6 py-3 rounded-[12px] hover:bg-orange-600 transition shadow-sm">Add</button>
            </div>
        </form>

        <div class="text-sm font-bold text-gray-400 uppercase tracking-wider mb-4">Existing Schedules</div>
        <div class="space-y-3 max-h-[300px] overflow-y-auto pr-2">
            @foreach($companies as $company)
                @foreach($company->routes as $route)
                    @foreach($route->schedules as $schedule)
                    <div x-show="activeRouteId == '{{ $route->id }}'" class="flex items-center justify-between bg-white border border-gray-100 p-4 rounded-[15px] shadow-sm">
                        <div>
                            <div class="font-black text-secondary">{{ \Carbon\Carbon::parse($schedule->departure_time)->format('M d, Y h:i A') }}</div>
                            <div class="text-xs font-bold text-gray-500 mt-1">{{ $schedule->available_seats }} Seats Available</div>
                        </div>
                        <form action="{{ route('admin.transport.schedule.destroy', $schedule) }}" method="POST">
                            @csrf
                            @method('DELETE')
                            <button type="submit" class="bg-red-50 text-red-600 hover:bg-red-500 hover:text-white px-3 py-2 rounded-[10px] transition text-xs font-bold">Remove</button>
                        </form>
                    </div>
                    @endforeach
                @endforeach
            @endforeach
            <div x-show="!document.querySelector('[x-show=\'activeRouteId == \\'' + activeRouteId + '\\'\']')" class="text-center py-6 text-gray-400 font-medium" style="display: none;">
                No schedules found for this route.
            </div>
        </div>
    </div>
</div>

</div>
@endsection
