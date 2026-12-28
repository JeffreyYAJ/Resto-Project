<script lang="ts">
  import { goto } from '$app/navigation';
  import { authMessages } from '#lib/auth-messages';
  import { registerCustomer, signInCustomer } from '#lib/auth';

  type FormMode = 'sign-in' | 'sign-up';

  const t = authMessages.fr;
  let mode = $state<FormMode>('sign-in');
  let firstName = $state('');
  let lastName = $state('');
  let whatsappPhone = $state('');
  let identifier = $state('');
  let password = $state('');
  let issuedIdentifier = $state('');
  let errorMessage = $state('');
  let pending = $state(false);

  async function submit(event: SubmitEvent) {
    event.preventDefault();
    if (pending) return;

    pending = true;
    errorMessage = '';
    try {
      if (mode === 'sign-up') {
        const result = await registerCustomer({ firstName, lastName, whatsappPhone, password });
        issuedIdentifier = result.customerIdentifier;
        return;
      }

      await signInCustomer(identifier, password);
      await goto('/restaurants');
    } catch (error) {
      const code = error instanceof Error ? error.message : '';
      errorMessage = code === 'invalid_credentials'
        ? t.invalidCredentials
        : mode === 'sign-up'
          ? t.registrationFailed
          : t.genericError;
    } finally {
      pending = false;
    }
  }

  function switchMode(nextMode: FormMode) {
    mode = nextMode;
    errorMessage = '';
    issuedIdentifier = '';
  }
</script>

<main class="mx-auto min-h-screen max-w-md px-4 py-8 text-slate-800">
  <div class="rounded-[2rem] border border-slate-200 bg-white/90 p-5 shadow-sm backdrop-blur-sm">
    <div class="mb-6 flex items-center justify-between">
      <div>
        <p class="text-xs font-bold uppercase tracking-[0.2em] text-amber-600">Restaurant U</p>
        <h1 class="mt-2 text-3xl font-bold text-slate-900">{mode === 'sign-in' ? t.title : t.signupTitle}</h1>
      </div>
      <a href="/" class="text-sm font-medium text-slate-500">{t.backHome}</a>
    </div>

    <p class="mb-5 text-sm text-slate-600">{t.intro}</p>
    <p class="mb-5 rounded-xl bg-slate-50 px-3 py-2 text-xs text-slate-600">{t.customerOnly}</p>

    {#if issuedIdentifier}
      <div class="space-y-4" aria-live="polite">
        <p class="text-sm font-semibold text-emerald-800">{t.accountCreated}</p>
        <div class="rounded-2xl bg-emerald-50 p-4">
          <p class="text-sm text-emerald-900">{t.identifierIssued}</p>
          <p class="mt-1 text-2xl font-black tracking-widest text-emerald-950">{issuedIdentifier}</p>
          <p class="mt-2 text-xs text-emerald-800">{t.saveIdentifier}</p>
        </div>
        <button
          type="button"
          onclick={() => switchMode('sign-in')}
          class="w-full rounded-2xl bg-slate-900 px-4 py-3 text-base font-semibold text-white"
        >{t.backToSignIn}</button>
      </div>
    {:else}
      <form class="space-y-4" onsubmit={submit}>
        {#if mode === 'sign-up'}
          <label class="block">
            <span class="mb-1 block text-sm font-medium text-slate-600">{t.firstName}</span>
            <input bind:value={firstName} autocomplete="given-name" required class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-base outline-none transition focus:border-amber-400 focus:bg-white" />
          </label>
          <label class="block">
            <span class="mb-1 block text-sm font-medium text-slate-600">{t.lastName}</span>
            <input bind:value={lastName} autocomplete="family-name" required class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-base outline-none transition focus:border-amber-400 focus:bg-white" />
          </label>
          <label class="block">
            <span class="mb-1 block text-sm font-medium text-slate-600">{t.whatsappPhone}</span>
            <input bind:value={whatsappPhone} autocomplete="tel" inputmode="tel" type="tel" placeholder={t.phoneHint} required class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-base outline-none transition focus:border-amber-400 focus:bg-white" />
          </label>
        {:else}
          <label class="block">
            <span class="mb-1 block text-sm font-medium text-slate-600">{t.identifier}</span>
            <input bind:value={identifier} autocomplete="username" autocapitalize="characters" maxlength="4" required class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-base uppercase outline-none transition focus:border-amber-400 focus:bg-white" />
          </label>
        {/if}

        <label class="block">
          <span class="mb-1 block text-sm font-medium text-slate-600">{t.password}</span>
          <input bind:value={password} autocomplete={mode === 'sign-in' ? 'current-password' : 'new-password'} type="password" required class="w-full rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-base outline-none transition focus:border-amber-400 focus:bg-white" />
        </label>

        {#if errorMessage}
          <p class="rounded-xl bg-red-50 px-3 py-2 text-sm text-red-800" role="alert">{errorMessage}</p>
        {/if}

        <button type="submit" disabled={pending} class="mt-2 w-full rounded-2xl bg-slate-900 px-4 py-3 text-base font-semibold text-white shadow-sm disabled:cursor-wait disabled:opacity-60">
          {pending ? '…' : mode === 'sign-in' ? t.signIn : t.signUp}
        </button>
      </form>

      <div class="mt-5 border-t border-slate-100 pt-4 text-center text-sm text-slate-600">
        {#if mode === 'sign-in'}
          <span>{t.createAccountPrompt}</span>
          <button type="button" onclick={() => switchMode('sign-up')} class="ml-1 font-semibold text-amber-800">{t.signUp}</button>
        {:else}
          <span>{t.existingAccountPrompt}</span>
          <button type="button" onclick={() => switchMode('sign-in')} class="ml-1 font-semibold text-amber-800">{t.backToSignIn}</button>
        {/if}
      </div>
    {/if}
  </div>
</main>
