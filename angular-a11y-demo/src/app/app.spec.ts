import { LiveAnnouncer } from '@angular/cdk/a11y';
import { TestBed } from '@angular/core/testing';
import axe from 'axe-core';
import { vi } from 'vitest';
import { App, LabTabId } from './app';
import {
  contrastRatio,
  passesAA,
  passesAAA,
  ratingLabel,
} from './utils/wcag-contrast';

async function runAxeInJsdom(element: HTMLElement) {
  // En jsdom deshabilitamos color-contrast (requiere renderizado real/canvas).
  // El contraste se valida en navegador con A11yAuditService y con pruebas unitarias de wcag-contrast.ts.
  return axe.run(element, {
    runOnly: {
      type: 'tag',
      values: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'],
    },
    rules: {
      'color-contrast': { enabled: false },
    },
  });
}

describe('A11y Lab — Angular (Pruebas automatizadas de accesibilidad)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [App],
    }).compileComponents();
  });

  describe('Auditoría axe-core WCAG 2.2 AA en todas las pestañas', () => {
    const tabs: LabTabId[] = ['semantics', 'form', 'keyboard', 'metrics'];

    for (const tab of tabs) {
      it(`Modo Accesible — pestaña "${tab}" tiene 0 violaciones axe-core`, async () => {
        const fixture = TestBed.createComponent(App);
        fixture.componentInstance.selectTab(tab);
        fixture.detectChanges();
        await fixture.whenStable();

        const results = await runAxeInJsdom(fixture.nativeElement as HTMLElement);
        expect(results.violations).toEqual([]);
      });
    }

    it('Modo Inaccesible — axe-core detecta violaciones reales (image-alt y button-name)', async () => {
      const fixture = TestBed.createComponent(App);
      fixture.componentInstance.toggleAccessibleMode();
      fixture.detectChanges();
      await fixture.whenStable();

      const results = await runAxeInJsdom(fixture.nativeElement as HTMLElement);
      const violationIds = results.violations.map((v) => v.id);

      expect(violationIds).toContain('image-alt');
      expect(violationIds).toContain('button-name');
    });

    it('Modo Inaccesible en Formulario — axe-core detecta campos sin label y submit sin nombre', async () => {
      const fixture = TestBed.createComponent(App);
      fixture.componentInstance.toggleAccessibleMode();
      fixture.componentInstance.selectTab('form');
      fixture.detectChanges();
      await fixture.whenStable();

      const results = await runAxeInJsdom(fixture.nativeElement as HTMLElement);
      const violationIds = results.violations.map((v) => v.id);

      expect(violationIds).toContain('label');
      expect(violationIds).toContain('button-name');
    });
  });

  describe('Interacción accesible: teclado, formulario, modal y LiveAnnouncer', () => {
    it('Navegación por teclado en tablist con ArrowRight, ArrowLeft, End y Home', () => {
      const fixture = TestBed.createComponent(App);
      fixture.detectChanges();
      const el = fixture.nativeElement as HTMLElement;
      const firstTab = el.querySelector<HTMLButtonElement>('#tab-semantics')!;

      firstTab.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight' }));
      fixture.detectChanges();
      expect(fixture.componentInstance.activeTab()).toBe('form');

      const secondTab = el.querySelector<HTMLButtonElement>('#tab-form')!;
      secondTab.dispatchEvent(new KeyboardEvent('keydown', { key: 'End' }));
      fixture.detectChanges();
      expect(fixture.componentInstance.activeTab()).toBe('metrics');

      const lastTab = el.querySelector<HTMLButtonElement>('#tab-metrics')!;
      lastTab.dispatchEvent(new KeyboardEvent('keydown', { key: 'Home' }));
      fixture.detectChanges();
      expect(fixture.componentInstance.activeTab()).toBe('semantics');
    });

    it('Formulario enfoca el resumen de errores (compatible con VoiceOver), expone aria-errormessage y permite saltar al campo inválido', async () => {
      const fixture = TestBed.createComponent(App);
      const announcer = TestBed.inject(LiveAnnouncer);
      const announceSpy = vi.spyOn(announcer, 'announce');

      fixture.componentInstance.selectTab('form');
      fixture.componentInstance.fullName.set('Sofía Martínez');
      fixture.componentInstance.email.set('correo-invalido');
      fixture.detectChanges();

      const el = fixture.nativeElement as HTMLElement;
      const submitBtn = el.querySelector<HTMLButtonElement>('[data-testid="submit-form"]')!;
      submitBtn.click();
      fixture.detectChanges();

      const emailInput = el.querySelector<HTMLInputElement>('#input-email')!;
      const errorSummary = el.querySelector<HTMLElement>('[data-testid="error-summary"]')!;

      // El foco debe ir al resumen de errores (y NO cortar el anuncio saltando directo al input)
      expect(document.activeElement).toBe(errorSummary);
      expect(errorSummary.getAttribute('role')).toBe('alert');
      expect(errorSummary.getAttribute('tabindex')).toBe('-1');

      // El campo de correo expone el error primero en aria-describedby y aria-errormessage
      expect(emailInput.getAttribute('aria-invalid')).toBe('true');
      expect(emailInput.getAttribute('aria-errormessage')).toBe('email-error');
      expect(emailInput.getAttribute('aria-describedby')).toBe('email-error email-help');
      expect(announceSpy).toHaveBeenCalled();

      // Activar el enlace del error dentro del resumen mueve el foco al campo de correo
      const errorLink = el.querySelector<HTMLButtonElement>(
        '[data-testid="error-link-input-email"]',
      )!;
      errorLink.click();
      expect(document.activeElement).toBe(emailInput);

      // La vista con errores visibles sigue pasando axe-core con 0 violaciones
      const results = await runAxeInJsdom(el);
      expect(results.violations).toEqual([]);
    });

    it('Modal accesible expone role="dialog", aria-modal="true" y cierra con Escape', () => {
      const fixture = TestBed.createComponent(App);
      fixture.componentInstance.selectTab('keyboard');
      fixture.detectChanges();

      const el = fixture.nativeElement as HTMLElement;
      el.querySelector<HTMLButtonElement>('[data-testid="open-modal-btn"]')!.click();
      fixture.detectChanges();

      const dialog = el.querySelector<HTMLElement>('[data-testid="accessible-modal"]')!;
      expect(dialog).toBeTruthy();
      expect(dialog.getAttribute('role')).toBe('dialog');
      expect(dialog.getAttribute('aria-modal')).toBe('true');

      document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape' }));
      fixture.detectChanges();
      expect(fixture.componentInstance.modalOpen()).toBe(false);
    });
  });

  describe('Cálculo de contraste WCAG 2.2 (wcag-contrast.ts)', () => {
    it('Negro sobre blanco alcanza ratio 21:1 (AAA)', () => {
      const ratio = contrastRatio('#000000', '#ffffff');
      expect(ratio).toBeCloseTo(21, 1);
      expect(passesAAA('#000000', '#ffffff')).toBe(true);
      expect(ratingLabel(ratio)).toContain('AAA');
    });

    it('Paleta principal de la app supera WCAG AA', () => {
      expect(passesAA('#ffffff', '#155e75')).toBe(true);
      expect(passesAA('#0f2942', '#ffffff')).toBe(true);
    });

    it('Anti-patrón gris suave sobre gris claro falla WCAG AA', () => {
      expect(passesAA('#9ca3af', '#f3f4f6')).toBe(false);
      expect(contrastRatio('#9ca3af', '#f3f4f6')).toBeLessThan(3);
    });
  });
});
