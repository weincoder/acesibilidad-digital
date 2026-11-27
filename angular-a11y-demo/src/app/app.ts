import { A11yModule, FocusMonitor, FocusOrigin, LiveAnnouncer } from '@angular/cdk/a11y';
import { CommonModule } from '@angular/common';
import {
  AfterViewInit,
  ChangeDetectorRef,
  Component,
  ElementRef,
  HostListener,
  OnDestroy,
  ViewChild,
  computed,
  inject,
  signal,
} from '@angular/core';
import { FormsModule } from '@angular/forms';
import { A11yAuditService, AuditReport } from './services/a11y-audit.service';
import {
  CONTRAST_PRESETS,
  ContrastPreset,
  contrastRatio,
  passesAA,
  passesAAA,
  ratingLabel,
} from './utils/wcag-contrast';

export type LabTabId = 'semantics' | 'form' | 'keyboard' | 'metrics';

interface TabDefinition {
  id: LabTabId;
  label: string;
}

export interface FormErrorItem {
  fieldId: 'input-name' | 'input-email';
  label: string;
  message: string;
}

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, FormsModule, A11yModule],
  templateUrl: './app.html',
  styleUrl: './app.css',
})
export class App implements AfterViewInit, OnDestroy {
  private readonly liveAnnouncer = inject(LiveAnnouncer);
  private readonly focusMonitor = inject(FocusMonitor);
  private readonly auditService = inject(A11yAuditService);
  private readonly cdr = inject(ChangeDetectorRef);

  @ViewChild('auditScope') auditScopeRef?: ElementRef<HTMLElement>;
  @ViewChild('errorSummary') errorSummaryRef?: ElementRef<HTMLElement>;
  @ViewChild('nameInput') nameInputRef?: ElementRef<HTMLInputElement>;
  @ViewChild('emailInput') emailInputRef?: ElementRef<HTMLInputElement>;
  @ViewChild('modalTrigger') modalTriggerRef?: ElementRef<HTMLButtonElement>;
  @ViewChild('focusMonitorButton') focusMonitorBtnRef?: ElementRef<HTMLButtonElement>;

  readonly tabs: TabDefinition[] = [
    { id: 'semantics', label: 'Semántica y ARIA' },
    { id: 'form', label: 'Formulario' },
    { id: 'keyboard', label: 'Teclado y Modal' },
    { id: 'metrics', label: 'Medición (axe-core)' },
  ];

  // Estado global del laboratorio
  readonly accessibleMode = signal(true);
  readonly activeTab = signal<LabTabId>('semantics');

  // Pestaña 1: Semántica y favoritos
  readonly isFavorite = signal(false);
  readonly statusMessage = signal('Aún no has guardado ningún taller.');

  // Pestaña 2: Formulario
  readonly fullName = signal('');
  readonly email = signal('');
  readonly assistivePreference = signal('Lector de pantalla');
  readonly captionsEnabled = signal(true);
  readonly formSubmitted = signal(false);
  readonly formSuccessMessage = signal('');

  readonly nameError = computed(() => {
    if (!this.formSubmitted()) return '';
    return this.fullName().trim().length < 2
      ? 'Ingresa tu nombre completo (mínimo 2 caracteres).'
      : '';
  });

  readonly emailError = computed(() => {
    if (!this.formSubmitted()) return '';
    const valid = /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(this.email().trim());
    return valid ? '' : 'Ingresa un correo electrónico válido.';
  });

  readonly formErrors = computed<FormErrorItem[]>(() => {
    const errors: FormErrorItem[] = [];
    if (this.nameError()) {
      errors.push({
        fieldId: 'input-name',
        label: 'Nombre completo',
        message: this.nameError(),
      });
    }
    if (this.emailError()) {
      errors.push({
        fieldId: 'input-email',
        label: 'Correo electrónico',
        message: this.emailError(),
      });
    }
    return errors;
  });

  // Pestaña 3: Teclado, foco y modal
  readonly tickets = signal(1);
  readonly modalOpen = signal(false);
  readonly lastFocusOrigin = signal<string>('Sin interacción todavía');

  // Pestaña 4: Medición y Contraste
  readonly contrastPresets = CONTRAST_PRESETS;
  readonly fgColor = signal('#0f2942');
  readonly bgColor = signal('#ffffff');
  readonly currentContrastRatio = computed(() =>
    contrastRatio(this.fgColor(), this.bgColor()),
  );
  readonly currentPassesAA = computed(() => passesAA(this.fgColor(), this.bgColor()));
  readonly currentPassesAAA = computed(() => passesAAA(this.fgColor(), this.bgColor()));
  readonly currentRatingLabel = computed(() =>
    ratingLabel(this.currentContrastRatio()),
  );

  readonly auditing = signal(false);
  readonly auditReport = signal<AuditReport | null>(null);

  ngAfterViewInit(): void {
    this.attachFocusMonitor();
  }

  ngOnDestroy(): void {
    if (this.focusMonitorBtnRef) {
      this.focusMonitor.stopMonitoring(this.focusMonitorBtnRef.nativeElement);
    }
  }

  private attachFocusMonitor(): void {
    if (this.focusMonitorBtnRef) {
      this.focusMonitor
        .monitor(this.focusMonitorBtnRef.nativeElement)
        .subscribe((origin: FocusOrigin) => {
          if (!origin) {
            this.lastFocusOrigin.set('Foco perdido (blur)');
          } else {
            const labels: Record<Exclude<FocusOrigin, null>, string> = {
              keyboard: 'Teclado (Tab / Shift+Tab)',
              mouse: 'Ratón (clic)',
              touch: 'Pantalla táctil',
              program: 'Programático (.focus())',
            };
            this.lastFocusOrigin.set(labels[origin]);
          }
        });
    }
  }

  toggleAccessibleMode(): void {
    const next = !this.accessibleMode();
    this.accessibleMode.set(next);
    this.auditReport.set(null);
    this.liveAnnouncer.announce(
      next
        ? 'Modo Accesible WCAG 2.2 AA activado.'
        : 'Modo Inaccesible con anti-patrones activado.',
      'polite',
    );
  }

  selectTab(tabId: LabTabId): void {
    this.activeTab.set(tabId);
    if (tabId === 'keyboard') {
      setTimeout(() => this.attachFocusMonitor(), 0);
    }
  }

  onTabKeydown(event: KeyboardEvent, index: number): void {
    let targetIndex = index;
    if (event.key === 'ArrowRight') {
      targetIndex = (index + 1) % this.tabs.length;
    } else if (event.key === 'ArrowLeft') {
      targetIndex = (index - 1 + this.tabs.length) % this.tabs.length;
    } else if (event.key === 'Home') {
      targetIndex = 0;
    } else if (event.key === 'End') {
      targetIndex = this.tabs.length - 1;
    } else {
      return;
    }

    event.preventDefault();
    const targetTab = this.tabs[targetIndex];
    this.selectTab(targetTab.id);

    const buttonEl = document.getElementById(`tab-${targetTab.id}`);
    buttonEl?.focus();
  }

  toggleFavorite(): void {
    const next = !this.isFavorite();
    this.isFavorite.set(next);
    const msg = next
      ? 'Taller "Diseño Inclusivo en Web" guardado en favoritos.'
      : 'Taller eliminado de favoritos.';
    this.statusMessage.set(msg);

    if (this.accessibleMode()) {
      this.liveAnnouncer.announce(msg, 'polite');
    }
  }

  focusField(fieldId: 'input-name' | 'input-email'): void {
    if (fieldId === 'input-name') {
      this.nameInputRef?.nativeElement.focus();
    } else {
      this.emailInputRef?.nativeElement.focus();
    }
  }

  submitForm(event: Event): void {
    event.preventDefault();
    this.formSubmitted.set(true);
    this.formSuccessMessage.set('');

    const errors = this.formErrors();
    if (errors.length > 0) {
      if (this.accessibleMode()) {
        // 1. Sincronizar el DOM antes de mover el foco para que #error-summary,
        //    aria-invalid, aria-errormessage y #email-error/#name-error ya existan.
        this.cdr.detectChanges();

        // 2. Enfocar el resumen de errores (patrón W3C WAI / GOV.UK) evita que
        //    VoiceOver corte el anuncio del error al saltar directo al label del input.
        this.errorSummaryRef?.nativeElement.focus();

        // 3. Anunciar en modo 'polite' para complementar sin interrumpir el foco actual.
        const summary = errors.map((e) => `${e.label}: ${e.message}`).join(' ');
        this.liveAnnouncer.announce(
          `Hay ${errors.length} ${errors.length === 1 ? 'error' : 'errores'} en el formulario. ${summary}`,
          'polite',
        );
      }
      return;
    }

    const msg = `Reserva confirmada para ${this.fullName().trim()} (${this.assistivePreference()}).`;
    this.formSuccessMessage.set(msg);

    if (this.accessibleMode()) {
      this.liveAnnouncer.announce(msg, 'polite');
    }
  }

  incrementTickets(): void {
    if (this.tickets() < 5) {
      this.tickets.update((v) => v + 1);
      if (this.accessibleMode()) {
        this.liveAnnouncer.announce(`${this.tickets()} entradas seleccionadas`, 'polite');
      }
    }
  }

  decrementTickets(): void {
    if (this.tickets() > 1) {
      this.tickets.update((v) => v - 1);
      if (this.accessibleMode()) {
        this.liveAnnouncer.announce(
          `${this.tickets()} ${this.tickets() === 1 ? 'entrada seleccionada' : 'entradas seleccionadas'}`,
          'polite',
        );
      }
    }
  }

  openModal(): void {
    this.modalOpen.set(true);
    if (this.accessibleMode()) {
      this.liveAnnouncer.announce('Diálogo de resumen abierto.', 'polite');
    }
  }

  closeModal(): void {
    this.modalOpen.set(false);
    if (this.accessibleMode()) {
      setTimeout(() => this.modalTriggerRef?.nativeElement.focus(), 0);
      this.liveAnnouncer.announce('Diálogo cerrado.', 'polite');
    }
  }

  @HostListener('document:keydown.escape')
  onEscapePressed(): void {
    if (this.modalOpen() && this.accessibleMode()) {
      this.closeModal();
    }
  }

  applyContrastPreset(preset: ContrastPreset): void {
    this.fgColor.set(preset.foreground);
    this.bgColor.set(preset.background);
  }

  async runLiveAudit(): Promise<void> {
    const scope = this.auditScopeRef?.nativeElement;
    if (!scope) return;

    this.auditing.set(true);
    try {
      const report = await this.auditService.runAudit(scope);
      this.auditReport.set(report);
      this.liveAnnouncer.announce(
        `Auditoría axe-core completada: ${report.violations.length} violaciones detectadas y ${report.passedRules} reglas aprobadas.`,
        'polite',
      );
    } finally {
      this.auditing.set(false);
    }
  }
}
