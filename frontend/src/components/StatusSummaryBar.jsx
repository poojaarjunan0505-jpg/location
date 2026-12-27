import { STATUS_META } from '../services/fleetStore';

const KEYS = ['all', 'overspeed', 'running', 'idle', 'stopped'];

export default function StatusSummaryBar({ vehicles, selected, onSelect }) {
  const countFor = (k) =>
    k === 'all' ? vehicles.length : vehicles.filter((v) => v.status === k).length;

  return (
    <div className="status-bar" role="tablist" aria-label="Vehicle status filter">
      {KEYS.map((key) => {
        const meta = STATUS_META[key];
        const isSelected = selected === key;
        return (
          <button
            key={key}
            type="button"
            role="tab"
            aria-selected={isSelected}
            className={`status-tile ${isSelected ? 'selected' : ''}`}
            style={{ background: meta.color }}
            onClick={() => onSelect(key)}
          >
            <span className="status-count">{countFor(key)}</span>
            <span className="status-label">{meta.label}</span>
          </button>
        );
      })}
    </div>
  );
}
