@extends('layouts.admin')

@section('content')
<div class="mb-10 flex flex-col md:flex-row md:items-end justify-between gap-4">
    <div>
        <h1 class="text-2xl font-black text-secondary tracking-tight mb-2">Financial Ledger</h1>
        <p class="text-gray-500 font-medium">Oversight of all movements and commissions</p>
    </div>
</div>

<div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-10">
    <div class="card flex flex-col">
        <div class="text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Total Volume Traded</div>
        <div class="text-3xl font-black text-secondary mt-auto">₦{{ number_format($totalVolume, 2) }}</div>
    </div>
    <div class="card flex flex-col">
        <div class="text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Estimated Commission (10%)</div>
        <div class="text-3xl font-black text-primary mt-auto">₦{{ number_format($commissionEarned, 2) }}</div>
    </div>
    <div class="card flex flex-col">
        <div class="text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">System Liquidity</div>
        <div class="text-3xl font-black text-secondary mt-auto">₦{{ number_format($totalVolume, 2) }}</div>
    </div>
</div>

<div class="card">
    <h3 class="text-xl font-black text-secondary tracking-tight mb-6">Recent Transactions</h3>
    <div class="overflow-x-auto">
        <table class="w-full text-left whitespace-nowrap">
            <thead>
                <tr class="text-xs font-bold text-gray-400 uppercase tracking-wider border-b border-gray-100">
                    <th class="pb-4 pr-6">Reference</th>
                    <th class="pb-4 pr-6">User / Wallet</th>
                    <th class="pb-4 pr-6">Amount</th>
                    <th class="pb-4 pr-6">Type</th>
                    <th class="pb-4 pr-6">Status</th>
                    <th class="pb-4 text-right">Timestamp</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-50">
                @foreach($transactions as $tx)
                <tr class="hover:bg-gray-50 transition">
                    <td class="py-4 pr-6">
                        <span class="font-mono text-gray-500 font-medium bg-gray-100 px-2 py-1 rounded-md text-sm">#{{ substr($tx->id, 0, 12) }}</span>
                    </td>
                    <td class="py-4 pr-6 font-semibold text-secondary">{{ $tx->user->name ?? 'System' }}</td>
                    <td class="py-4 pr-6 font-bold text-secondary">₦{{ number_format($tx->amount, 2) }}</td>
                    <td class="py-4 pr-6">
                        @if($tx->type === 'deposit')
                            <span class="text-green-600 font-bold text-sm uppercase tracking-wider">{{ $tx->type }}</span>
                        @elseif($tx->type === 'withdrawal')
                            <span class="text-red-500 font-bold text-sm uppercase tracking-wider">{{ $tx->type }}</span>
                        @else
                            <span class="text-primary font-bold text-sm uppercase tracking-wider">{{ $tx->type }}</span>
                        @endif
                    </td>
                    <td class="py-4 pr-6">
                        <span class="bg-green-50 text-green-600 px-3 py-1.5 rounded-[15px] text-[10px] font-black tracking-widest uppercase">Success</span>
                    </td>
                    <td class="py-4 text-right text-gray-500 font-medium text-sm">
                        {{ $tx->created_at->format('M d, H:i') }}
                    </td>
                </tr>
                @endforeach
                
                @if($transactions->isEmpty())
                <tr>
                    <td colspan="6" class="py-10 text-center text-gray-400 font-medium">No transaction history recorded.</td>
                </tr>
                @endif
            </tbody>
        </table>
    </div>

    @if($transactions->hasPages())
    <div class="mt-8 border-t border-gray-100 pt-6">
        {{ $transactions->links() }}
    </div>
    @endif
</div>
@endsection
