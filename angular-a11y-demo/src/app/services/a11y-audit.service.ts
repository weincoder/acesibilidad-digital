import { Injectable } from '@angular/core';
import type { AxeResults, Result } from 'axe-core';

export interface AuditViolationSummary {
  id: string;
  impact: string;
  help: string;
  helpUrl: string;
  wcagTags: string[];
  nodesCount: number;
  targets: string[];
}

export interface AuditReport {
  timestamp: string;
  passedRules: number;
  incompleteRules: number;
  violations: AuditViolationSummary[];
}

/**
 * Servicio que encapsula axe-core (cargado de forma diferida) para ejecutar mediciones
 * WCAG 2.0/2.1/2.2 A y AA directamente en el navegador sobre cualquier contenedor del DOM.
 */
@Injectable({ providedIn: 'root' })
export class A11yAuditService {
  async runAudit(context: HTMLElement): Promise<AuditReport> {
    const axeModule = await import('axe-core');
    const axe = axeModule.default ?? axeModule;
    const results: AxeResults = await axe.run(context, {
      runOnly: {
        type: 'tag',
        values: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'],
      },
    });

    return {
      timestamp: new Date().toLocaleTimeString('es-ES'),
      passedRules: results.passes.length,
      incompleteRules: results.incomplete.length,
      violations: results.violations.map((v: Result) => ({
        id: v.id,
        impact: v.impact ?? 'moderate',
        help: v.help,
        helpUrl: v.helpUrl,
        wcagTags: v.tags.filter((t) => t.startsWith('wcag')),
        nodesCount: v.nodes.length,
        targets: v.nodes.map((n) => n.target.join(' ')),
      })),
    };
  }
}
