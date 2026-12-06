@extends('layouts.admin')

@section('content')
<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">OTP Requests</h1>
        <p class="text-gray-500 font-medium">Real-time verification codes for pending user requests</p>
    </div>
</div>

<div class="card">
    @if($users->isEmpty())
        <div class="text-center py-20 text-gray-500 font-medium">
            <p>No pending OTP requests found.</p>
        </div>
    @else
        <div class="overflow-x-auto">
            <table class="w-full text-left whitespace-nowrap">
                <thead>
                    <tr class="text-xs font-bold text-gray-400 uppercase tracking-wider border-b border-gray-100">
                        <th class="pb-4 pr-6">User / Phone</th>
                        <th class="pb-4 pr-6">OTP Code</th>
                        <th class="pb-4 pr-6">Expires</th>
                        <th class="pb-4 pr-6">Status</th>
                        <th class="pb-4 text-right">Last Requested</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-gray-50">
                    @foreach($users as $user)
                    <tr class="hover:bg-gray-50 transition group">
                        <td class="py-5 pr-6">
                            <div class="flex items-center space-x-4">
                                <div class="w-10 h-10 rounded-[12px] bg-gray-100 flex items-center justify-center text-secondary font-black text-sm group-hover:bg-primary group-hover:text-white transition">
                                    {{ substr($user->phone, -2) }}
                                </div>
                                <div>
                                    <div class="font-bold text-secondary">{{ $user->phone }}</div>
                                    <div class="text-xs font-medium text-gray-500 mt-0.5">{{ $user->name ?? 'New User' }} <span class="uppercase tracking-widest text-[9px] bg-gray-200 px-1.5 py-0.5 rounded ml-1">{{ $user->user_type }}</span></div>
                                </div>
                            </div>
                        </td>
                        <td class="py-5 pr-6">
                            <span class="font-mono text-xl font-black text-green-500 tracking-[0.3em] bg-green-50 px-3 py-1.5 rounded-[10px] border border-green-100">{{ $user->otp_code }}</span>
                        </td>
                        <td class="py-5 pr-6 text-sm text-gray-500 font-medium">
                            {{ $user->otp_expires_at ? $user->otp_expires_at->timezone('Africa/Lagos')->format('H:i:s') : 'N/A' }}
                        </td>
                        <td class="py-5 pr-6">
                            @if($user->otp_expires_at && $user->otp_expires_at->isFuture())
                                <span class="bg-green-50 text-green-600 px-3 py-1.5 rounded-[15px] text-[10px] font-black tracking-widest uppercase">Active</span>
                            @else
                                <span class="bg-red-50 text-red-500 px-3 py-1.5 rounded-[15px] text-[10px] font-black tracking-widest uppercase">Expired</span>
                            @endif
                        </td>
                        <td class="py-5 text-right text-sm text-gray-500 font-medium">
                            {{ $user->updated_at->diffForHumans() }}
                        </td>
                    </tr>
                    @endforeach
                </tbody>
            </table>
        </div>

        @if($users->hasPages())
        <div class="mt-8 border-t border-gray-100 pt-6">
            {{ $users->links() }}
        </div>
        @endif
    @endif
</div>
@endsection
