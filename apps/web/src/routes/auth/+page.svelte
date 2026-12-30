<script lang="ts">
	import { supabase } from '../../lib/supabase';

	let mode: 'login' | 'register' = $state('login');
	let identifier = $state('');
	let password = $state('');
	let firstName = $state('');
	let lastName = $state('');
	let whatsappPhone = $state('');
	let loading = $state(false);
	let message = $state('');
	let error = $state('');

	async function login() {
		error = '';
		message = '';
		loading = true;
		const normalized = identifier.trim().toUpperCase();
		const { error: signInError } = await supabase.auth.signInWithPassword({
			email: `${normalized.toLowerCase()}@resto-u.local`,
			password
		});
		loading = false;
		if (signInError) {
			error = 'Identifiant ou mot de passe incorrect.';
			return;
		}
		window.location.href = '/restaurants';
	}

	async function register() {
		error = '';
		message = '';
		loading = true;
		const { data, error: invokeError } = await supabase.functions.invoke('register-customer', {
			body: { firstName, lastName, whatsappPhone, password }
		});
		loading = false;
		if (invokeError) {
			error = 'Impossible de créer le compte.';
			return;
		}
		message = `Compte créé. Votre identifiant est ${data.identifier}.`;
		identifier = data.identifier;
		mode = 'login';
	}
</script>

<main class="mx-auto min-h-screen max-w-md px-4 py-8 pb-24 text-slate-800">
	<div class="rounded-[2rem] border border-slate-200 bg-white/90 p-5 shadow-sm">
		<div class="mb-6 flex items-center justify-between">
			<div>
				<p class="text-xs font-bold uppercase tracking-[0.2em] text-amber-600">Restaurant U</p>
				<h1 class="mt-2 text-3xl font-bold text-slate-900">{mode === 'login' ? 'Connexion' : 'Créer un compte'}</h1>
			</div>
			<a href="/" class="text-sm font-medium text-slate-500">Retour</a>
		</div>

		{#if mode === 'login'}
			<form class="space-y-4" onsubmit={(event) => { event.preventDefault(); login(); }}>
				<label class="block">
					<span class="mb-1 block text-sm font-medium text-slate-600">Identifiant</span>
					<input bind:value={identifier} autocomplete="username" required maxlength="4" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-base uppercase outline-none focus:border-amber-400 focus:bg-white" />
				</label>
				<label class="block">
					<span class="mb-1 block text-sm font-medium text-slate-600">Mot de passe</span>
					<input bind:value={password} type="password" autocomplete="current-password" required minlength="8" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-base outline-none focus:border-amber-400 focus:bg-white" />
				</label>
				<button type="submit" disabled={loading} class="mt-2 w-full rounded-2xl bg-slate-900 px-4 py-3 text-base font-semibold text-white disabled:opacity-60">{loading ? 'Connexion…' : 'Se connecter'}</button>
				<button type="button" onclick={() => mode = 'register'} class="w-full rounded-2xl border border-slate-200 bg-white px-4 py-3 text-base font-semibold text-slate-700">Créer un compte</button>
			</form>
		{:else}
			<form class="space-y-4" onsubmit={(event) => { event.preventDefault(); register(); }}>
				<label class="block"><span class="mb-1 block text-sm">Prénom</span><input bind:value={firstName} autocomplete="given-name" required class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3" /></label>
				<label class="block"><span class="mb-1 block text-sm">Nom</span><input bind:value={lastName} autocomplete="family-name" required class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3" /></label>
				<label class="block"><span class="mb-1 block text-sm">Numéro WhatsApp</span><input bind:value={whatsappPhone} type="tel" autocomplete="tel" required class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3" /></label>
				<label class="block"><span class="mb-1 block text-sm">Mot de passe</span><input bind:value={password} type="password" autocomplete="new-password" required minlength="8" class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3" /></label>
				<button type="submit" disabled={loading} class="w-full rounded-2xl bg-slate-900 px-4 py-3 font-semibold text-white disabled:opacity-60">{loading ? 'Création…' : 'Créer mon compte'}</button>
				<button type="button" onclick={() => mode = 'login'} class="w-full text-sm font-medium text-slate-600">J’ai déjà un compte</button>
			</form>
		{/if}

		{#if error}<p class="mt-4 rounded-2xl bg-red-50 px-4 py-3 text-sm text-red-700" role="alert">{error}</p>{/if}
		{#if message}<p class="mt-4 rounded-2xl bg-emerald-50 px-4 py-3 text-sm text-emerald-800" role="status">{message}</p>{/if}
	</div>
</main>
