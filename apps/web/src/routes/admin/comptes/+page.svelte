<script lang="ts">
	import { onMount } from 'svelte';
	import { supabase } from '../../../lib/supabase';

	type Account = { id: string; name: string; role: 'restaurant' | 'restaurant_admin' | 'driver'; active: boolean };

	let accounts = $state<Account[]>([]);
	let search = $state('');
	let loading = $state(true);
	let error = $state('');

	const visibleAccounts = $derived(accounts.filter((account) =>
		account.name.toLowerCase().includes(search.toLowerCase())
	));

	onMount(async () => {
		const { data: { user } } = await supabase.auth.getUser();
		if (!user) {
			window.location.href = '/auth';
			return;
		}
		const { data: profile } = await supabase.from('profiles').select('role').eq('id', user.id).maybeSingle();
		if (profile?.role !== 'admin') {
			window.location.href = '/';
			return;
		}

		const [restaurants, admins, drivers] = await Promise.all([
			supabase.from('restaurants').select('id,name,status'),
			supabase.from('restaurant_admins').select('profile_id,restaurants(name)'),
			supabase.from('drivers').select('driver_id,first_name,last_name,is_active')
		]);
		if (restaurants.error || admins.error || drivers.error) {
			error = 'Impossible de charger les comptes.';
			loading = false;
			return;
		}

		accounts = [
			...((restaurants.data ?? []) as { id: string; name: string; status: string }[]).map((item: { id: string; name: string; status: string }) => ({ id: item.id, name: item.name, role: 'restaurant' as const, active: item.status === 'active' })),
			...((admins.data ?? []) as unknown as { profile_id: string; restaurants: { name: string }[] }[]).map((item: { profile_id: string; restaurants: { name: string }[] }) => ({ id: item.profile_id, name: item.restaurants?.[0]?.name ?? 'Sous-administrateur', role: 'restaurant_admin' as const, active: true })),
			...((drivers.data ?? []) as { driver_id: string; first_name: string; last_name: string; is_active: boolean }[]).map((item: { driver_id: string; first_name: string; last_name: string; is_active: boolean }) => ({ id: item.driver_id, name: `${item.first_name} ${item.last_name}`, role: 'driver' as const, active: item.is_active }))
		];
		loading = false;
	});

	function roleLabel(role: Account['role']) {
		if (role === 'restaurant') return 'Restaurant';
		if (role === 'restaurant_admin') return 'Sous-administrateur';
		return 'Livreur';
	}
</script>

<main class="mx-auto min-h-screen max-w-md px-4 py-6 pb-24">
	<div class="mb-5 flex items-end justify-between">
		<div>
			<p class="text-xs font-bold uppercase tracking-[0.18em] text-amber-700">Administration</p>
			<h1 class="mt-1 text-2xl font-bold text-slate-900">Comptes</h1>
		</div>
		<a href="/admin/comptes/nouveau" class="rounded-xl bg-slate-900 px-4 py-3 text-sm font-semibold text-white">Créer un compte</a>
	</div>

	<label class="mb-4 block">
		<span class="sr-only">Rechercher un compte</span>
		<input bind:value={search} placeholder="Rechercher un compte" class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3 shadow-sm" />
	</label>

	{#if loading}
		<p class="rounded-2xl border border-slate-200 bg-white p-4 text-sm text-slate-500">Chargement…</p>
	{:else if error}
		<p class="rounded-2xl bg-red-50 p-4 text-sm text-red-700">{error}</p>
	{:else if visibleAccounts.length === 0}
		<p class="rounded-2xl border border-dashed border-slate-300 p-6 text-center text-sm text-slate-500">Aucun compte ne correspond.</p>
	{:else}
		<div class="space-y-2">
			{#each visibleAccounts as account}
				<article class="flex items-center justify-between rounded-2xl border border-slate-200 bg-white p-4">
					<div>
						<h2 class="font-semibold text-slate-900">{account.name}</h2>
						<p class="mt-1 text-sm text-slate-500">{roleLabel(account.role)}</p>
					</div>
					<span class={`rounded-full px-2.5 py-1 text-xs font-semibold ${account.active ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-600'}`}>{account.active ? 'Actif' : 'Désactivé'}</span>
				</article>
			{/each}
		</div>
	{/if}
</main>
