<script lang="ts">
	import { onMount } from 'svelte';
	import { supabase } from '../../../../lib/supabase';

	let accountType = $state<'restaurant' | 'restaurant_admin' | 'driver'>('restaurant');
	let name = $state('');
	let slug = $state('');
	let phone = $state('');
	let email = $state('');
	let password = $state('');
	let firstName = $state('');
	let lastName = $state('');
	let restaurantId = $state('');
	let restaurants = $state<{ id: string; name: string }[]>([]);
	let loading = $state(false);
	let error = $state('');
	let success = $state('');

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
		const { data } = await supabase.from('restaurants').select('id,name').eq('status', 'active').order('name');
		restaurants = data ?? [];
	});

	async function createAccount() {
		loading = true;
		error = '';
		success = '';
		const body = { accountType, name, slug, phone, email, password, firstName, lastName, restaurantId };
		const { data, error: invokeError } = await supabase.functions.invoke('create-account', { body });
		loading = false;
		if (invokeError) {
			error = data?.error ?? 'Impossible de créer le compte.';
			return;
		}
		success = 'Compte créé.';
		name = ''; slug = ''; phone = ''; email = ''; password = ''; firstName = ''; lastName = ''; restaurantId = '';
	}
</script>

<main class="mx-auto min-h-screen max-w-md px-4 py-6 pb-24">
	<a href="/admin/comptes" class="text-sm font-medium text-slate-500">← Retour aux comptes</a>
	<h1 class="mt-3 text-2xl font-bold text-slate-900">Créer un compte</h1>

	<form class="mt-5 space-y-4" onsubmit={(event) => { event.preventDefault(); createAccount(); }}>
		<fieldset>
			<legend class="mb-2 text-sm font-medium text-slate-700">Type de compte</legend>
			<div class="grid grid-cols-1 gap-2">
				<label class="flex items-center gap-3 rounded-2xl border border-slate-200 bg-white p-3"><input type="radio" bind:group={accountType} value="restaurant" /> <span>Restaurant</span></label>
				<label class="flex items-center gap-3 rounded-2xl border border-slate-200 bg-white p-3"><input type="radio" bind:group={accountType} value="restaurant_admin" /> <span>Sous-administrateur de restaurant</span></label>
				<label class="flex items-center gap-3 rounded-2xl border border-slate-200 bg-white p-3"><input type="radio" bind:group={accountType} value="driver" /> <span>Livreur</span></label>
			</div>
		</fieldset>

		{#if accountType === 'restaurant'}
			<label class="block"><span class="mb-1 block text-sm">Nom du restaurant</span><input bind:value={name} required class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3" /></label>
			<label class="block"><span class="mb-1 block text-sm">Identifiant URL</span><input bind:value={slug} required pattern="[a-z0-9-]+" class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3" /></label>
			<label class="block"><span class="mb-1 block text-sm">Téléphone</span><input bind:value={phone} type="tel" class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3" /></label>
		{:else if accountType === 'restaurant_admin'}
			<label class="block"><span class="mb-1 block text-sm">Restaurant</span><select bind:value={restaurantId} required class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3"><option value="">Choisir un restaurant</option>{#each restaurants as restaurant}<option value={restaurant.id}>{restaurant.name}</option>{/each}</select></label>
			<label class="block"><span class="mb-1 block text-sm">Adresse électronique</span><input bind:value={email} type="email" autocomplete="username" required class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3" /></label>
			<label class="block"><span class="mb-1 block text-sm">Mot de passe</span><input bind:value={password} type="password" autocomplete="new-password" minlength="8" required class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3" /></label>
		{:else}
			<div class="grid grid-cols-2 gap-3">
				<label class="block"><span class="mb-1 block text-sm">Prénom</span><input bind:value={firstName} required class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3" /></label>
				<label class="block"><span class="mb-1 block text-sm">Nom</span><input bind:value={lastName} required class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3" /></label>
			</div>
			<label class="block"><span class="mb-1 block text-sm">Téléphone</span><input bind:value={phone} type="tel" required class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3" /></label>
			<label class="block"><span class="mb-1 block text-sm">Adresse électronique</span><input bind:value={email} type="email" autocomplete="username" required class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3" /></label>
			<label class="block"><span class="mb-1 block text-sm">Mot de passe</span><input bind:value={password} type="password" autocomplete="new-password" minlength="8" required class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3" /></label>
		{/if}

		{#if error}<p class="rounded-2xl bg-red-50 px-4 py-3 text-sm text-red-700" role="alert">{error}</p>{/if}
		{#if success}<p class="rounded-2xl bg-emerald-50 px-4 py-3 text-sm text-emerald-800" role="status">{success}</p>{/if}
		<button type="submit" disabled={loading} class="w-full rounded-2xl bg-slate-900 px-4 py-3 font-semibold text-white disabled:opacity-60">{loading ? 'Création…' : 'Créer le compte'}</button>
	</form>
</main>
