<script lang="ts">
  import { orders } from '../../lib/mock-data';

  const statusStyles: Record<string, string> = {
    'En préparation': 'bg-amber-100 text-amber-700',
    'En livraison': 'bg-emerald-100 text-emerald-700',
    'Livrée': 'bg-slate-200 text-slate-700',
    'À confirmer': 'bg-rose-100 text-rose-700'
  };

  const tabs = ['Tous', 'En cours', 'Livrées'];
</script>

<main class="mx-auto min-h-screen max-w-[430px] bg-[#f7f3ef] px-4 pb-24 pt-5 text-slate-800">
  <header class="flex items-center justify-between">
    <div>
      <p class="text-[11px] font-black uppercase tracking-[0.18em] text-amber-600">Client</p>
      <h1 class="mt-2 text-[30px] font-black tracking-[-0.05em] text-slate-900">Mes commandes</h1>
    </div>
    <button class="flex h-11 w-11 items-center justify-center rounded-full bg-[#003820] text-sm font-bold text-white shadow-sm">
      3A17
    </button>
  </header>

  <section class="mt-5 rounded-[22px] bg-[#003820] p-4 text-white shadow-sm">
    <div class="flex items-center justify-between">
      <div>
        <p class="text-[11px] font-black uppercase tracking-[0.16em] text-white/70">Solde actif</p>
        <div class="mt-2 text-[26px] font-black tracking-[-0.04em]">3 commandes</div>
      </div>
      <div class="rounded-full bg-white/10 px-2.5 py-1 text-[10px] font-black uppercase tracking-[0.12em] text-[#dfece5]">
        {orders.filter((order) => order.status !== 'Livrée').length} en cours
      </div>
    </div>
  </section>

  <section class="mt-5">
    <div class="flex gap-2 overflow-x-auto pb-1">
      {#each tabs as tab}
        <button class={`rounded-full px-3 py-2 text-[12px] font-bold ${tab === 'Tous' ? 'bg-[#003820] text-white' : 'bg-white text-slate-600 ring-1 ring-slate-200'}`}>
          {tab}
        </button>
      {/each}
    </div>
  </section>

  <section class="mt-5 space-y-4">
    {#each orders as order}
      <a href={`/commandes/${order.id}`} class="block rounded-[22px] border border-slate-200 bg-white p-4 shadow-sm">
        <div class="flex items-start justify-between gap-3">
          <div>
            <p class="text-[11px] font-black uppercase tracking-[0.18em] text-slate-500">{order.id}</p>
            <h2 class="mt-1 text-[18px] font-black text-slate-900">{order.restaurant}</h2>
          </div>
          <span class={`rounded-full px-2.5 py-1 text-[10px] font-black uppercase tracking-[0.1em] ${statusStyles[order.status] ?? 'bg-slate-200 text-slate-700'}`}>
            {order.status}
          </span>
        </div>

        <div class="mt-3 space-y-1 text-[13px] leading-5 text-slate-600">
          {#each order.items as item}
            <p>• {item}</p>
          {/each}
        </div>

        <div class="mt-4 flex items-center justify-between text-[12px] text-slate-500">
          <span>{order.date}</span>
          <span class="font-black text-slate-900">{order.total.toLocaleString('fr-CM')} FCFA</span>
        </div>

        <div class="mt-3 flex items-center justify-between border-t border-slate-200 pt-3 text-[13px] text-slate-600">
          <span>Estimation</span>
          <span class="font-black text-amber-700">{order.eta}</span>
        </div>
      </a>
    {/each}
  </section>
</main>
