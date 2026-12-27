export default function VehicleSvg({ type, color = '#1e88e5', statusColor = '#28a745' }) {
  return (
    <div style={{ position: 'relative', width: 92, height: 50 }}>
      <svg viewBox="0 0 100 54" width="92" height="50" aria-hidden="true">
        <ellipse cx="50" cy="48" rx="38" ry="3.5" fill="rgba(0,0,0,0.14)" />
        {type === 'bus' && (
          <>
            <rect x="8" y="10" width="84" height="32" rx="6" fill={color} />
            <rect x="8" y="32" width="84" height="6" fill="rgba(0,0,0,0.2)" />
            {[14, 32, 50, 68].map((x) => (
              <rect key={x} x={x} y="15" width="14" height="12" rx="2" fill="#d5eaf8" />
            ))}
            <circle cx="88" cy="36" r="2.5" fill="#fff59d" />
            <circle cx="25" cy="42" r="7" fill="#262626" />
            <circle cx="25" cy="42" r="3" fill="#dadada" />
            <circle cx="74" cy="42" r="7" fill="#262626" />
            <circle cx="74" cy="42" r="3" fill="#dadada" />
          </>
        )}
        {type === 'lorry' && (
          <>
            <rect x="6" y="10" width="54" height="30" rx="4" fill="#eceff1" />
            <rect x="6" y="10" width="54" height="6" fill={color} />
            <path d="M61 16 L80 16 L90 28 L90 40 L61 40 Z" fill={color} />
            <rect x="66" y="20" width="15" height="9" rx="2" fill="#d5eaf8" />
            <rect x="6" y="36" width="84" height="4" fill="rgba(0,0,0,0.2)" />
            <circle cx="87" cy="34" r="2.3" fill="#fff59d" />
            <circle cx="22" cy="42" r="6.5" fill="#262626" />
            <circle cx="22" cy="42" r="2.8" fill="#dadada" />
            <circle cx="44" cy="42" r="6.5" fill="#262626" />
            <circle cx="44" cy="42" r="2.8" fill="#dadada" />
            <circle cx="76" cy="42" r="6.5" fill="#262626" />
            <circle cx="76" cy="42" r="2.8" fill="#dadada" />
          </>
        )}
        {type === 'van' && (
          <>
            <rect x="10" y="12" width="78" height="29" rx="7" fill={color} />
            <rect x="10" y="32" width="78" height="5" fill="rgba(0,0,0,0.2)" />
            <rect x="16" y="17" width="22" height="11" rx="2" fill="#d5eaf8" />
            <rect x="42" y="17" width="20" height="11" rx="2" fill="#d5eaf8" />
            <rect x="66" y="17" width="15" height="11" rx="2" fill="#d5eaf8" />
            <circle cx="84" cy="35" r="2.3" fill="#fff59d" />
            <circle cx="27" cy="42" r="6.8" fill="#262626" />
            <circle cx="27" cy="42" r="3" fill="#dadada" />
            <circle cx="73" cy="42" r="6.8" fill="#262626" />
            <circle cx="73" cy="42" r="3" fill="#dadada" />
          </>
        )}
        {type === 'bike' && (
          <>
            <circle cx="27" cy="38" r="9" fill="#262626" />
            <circle cx="27" cy="38" r="4" fill="#dadada" />
            <circle cx="72" cy="38" r="9" fill="#262626" />
            <circle cx="72" cy="38" r="4" fill="#dadada" />
            <path d="M27 38 L46 25 L64 25 L72 38" stroke={color} strokeWidth="4.5" strokeLinecap="round" fill="none" />
            <rect x="33" y="21" width="23" height="6" rx="3" fill="rgba(0,0,0,0.45)" />
            <circle cx="69" cy="22" r="3" fill="#fff59d" />
          </>
        )}
        {type === 'car' && (
          <>
            <rect x="8" y="24" width="84" height="16" rx="7" fill={color} />
            <path d="M23 25 L35 12 L64 12 L77 25 Z" fill={color} />
            <path d="M28 24 L37 15 L49 15 L49 24 Z" fill="#d5eaf8" />
            <path d="M52 15 L62 15 L72 24 L52 24 Z" fill="#d5eaf8" />
            <rect x="10" y="34" width="80" height="3.5" fill="rgba(0,0,0,0.2)" />
            <circle cx="87" cy="31" r="2.4" fill="#fff59d" />
            <circle cx="26" cy="40" r="7" fill="#262626" />
            <circle cx="26" cy="40" r="3" fill="#dadada" />
            <circle cx="74" cy="40" r="7" fill="#262626" />
            <circle cx="74" cy="40" r="3" fill="#dadada" />
          </>
        )}
      </svg>
      <span
        style={{
          position: 'absolute',
          top: 2,
          right: 2,
          width: 10,
          height: 10,
          borderRadius: '50%',
          background: statusColor,
          border: '1.5px solid #fff',
        }}
      />
    </div>
  );
}
