# Performance Optimization Guide

## Bundle Optimization

### Code Splitting Strategies

```typescript
// Route-based splitting
const Dashboard = lazy(() => import('@/components/Dashboard'));
const Profile = lazy(() => import('@/components/Profile'));

// Feature-based splitting
const UploadFeature = lazy(() => import('@/features/upload/UploadComponent'));

// Component-level splitting for heavy components
const DataVisualization = lazy(() => import('@/components/DataVisualization'));
```

### Dynamic Imports

```typescript
// Conditional feature loading
const loadAnalytics = async () => {
  if (process.env.NODE_ENV === 'production') {
    const { initAnalytics } = await import('@/utils/analytics');
    return initAnalytics();
  }
};

// Library splitting
const loadChartLibrary = async () => {
  const [{ Chart }, { registerables }] = await Promise.all([
    import('chart.js'),
    import('chart.js/auto')
  ]);
  Chart.register(...registerables);
  return Chart;
};
```

## React Performance Patterns

### Memoization Best Practices

```typescript
// Component memoization with custom comparison
const ExpensiveComponent = memo(({ data, settings }: Props) => {
  return <ComplexVisualization data={data} settings={settings} />;
}, (prevProps, nextProps) => {
  // Custom shallow comparison for complex objects
  return (
    prevProps.data.id === nextProps.data.id &&
    prevProps.settings.theme === nextProps.settings.theme
  );
});

// Callback memoization with stable references
const useStableCallback = <T extends (...args: any[]) => any>(
  callback: T,
  deps: React.DependencyList
): T => {
  const callbackRef = useRef<T>(callback);
  const depsRef = useRef(deps);
  
  if (!areEqual(deps, depsRef.current)) {
    callbackRef.current = callback;
    depsRef.current = deps;
  }
  
  return callbackRef.current;
};
```

### Virtual Scrolling

```typescript
import { FixedSizeList as List } from 'react-window';

interface VirtualizedListProps {
  items: any[];
  itemHeight: number;
  containerHeight: number;
}

const VirtualizedList: React.FC<VirtualizedListProps> = ({
  items,
  itemHeight,
  containerHeight
}) => {
  const Row = ({ index, style }: { index: number; style: React.CSSProperties }) => (
    <div style={style}>
      <ItemComponent data={items[index]} />
    </div>
  );

  return (
    <List
      height={containerHeight}
      itemCount={items.length}
      itemSize={itemHeight}
      itemData={items}
    >
      {Row}
    </List>
  );
};
```

## State Management Optimization

### Selector Optimization

```typescript
// Memoized selectors with reselect
import { createSelector } from '@reduxjs/toolkit';

const selectUserData = (state: RootState) => state.user.data;
const selectUserPreferences = (state: RootState) => state.user.preferences;

const selectUserProfile = createSelector(
  [selectUserData, selectUserPreferences],
  (userData, preferences) => ({
    ...userData,
    displayName: `${userData.firstName} ${userData.lastName}`,
    theme: preferences.theme,
  })
);

// Normalized state structure
interface NormalizedState {
  users: {
    byId: Record<string, User>;
    allIds: string[];
  };
  posts: {
    byId: Record<string, Post>;
    allIds: string[];
  };
}
```

## Rendering Optimization

### Virtualization for Large Datasets

```typescript
import { useVirtual } from '@tanstack/react-virtual';

const LargeList: React.FC<{ items: Item[] }> = ({ items }) => {
  const parentRef = useRef<HTMLDivElement>(null);
  
  const virtualizer = useVirtual({
    size: items.length,
    parentRef,
    estimateSize: useCallback(() => 35, []),
    overscan: 5,
  });

  return (
    <div
      ref={parentRef}
      className="h-96 overflow-auto"
    >
      <div
        style={{
          height: `${virtualizer.totalSize}px`,
          width: '100%',
          position: 'relative',
        }}
      >
        {virtualizer.virtualItems.map((virtualItem) => (
          <div
            key={virtualItem.index}
            style={{
              position: 'absolute',
              top: 0,
              left: 0,
              width: '100%',
              height: `${virtualItem.size}px`,
              transform: `translateY(${virtualItem.start}px)`,
            }}
          >
            <ItemComponent item={items[virtualItem.index]} />
          </div>
        ))}
      </div>
    </div>
  );
};
```

## Image and Asset Optimization

### Responsive Image Loading

```typescript
const OptimizedImage: React.FC<{
  src: string;
  alt: string;
  sizes: string;
}> = ({ src, alt, sizes }) => {
  const [isLoaded, setIsLoaded] = useState(false);
  
  return (
    <div className="relative overflow-hidden">
      {!isLoaded && (
        <div className="absolute inset-0 bg-gray-200 animate-pulse" />
      )}
      <img
        src={src}
        alt={alt}
        sizes={sizes}
        loading="lazy"
        decoding="async"
        onLoad={() => setIsLoaded(true)}
        className={`transition-opacity duration-300 ${
          isLoaded ? 'opacity-100' : 'opacity-0'
        }`}
      />
    </div>
  );
};
```

## Performance Monitoring

### Core Web Vitals Tracking

```typescript
import { getCLS, getFID, getFCP, getLCP, getTTFB } from 'web-vitals';

const reportWebVitals = (metric: any) => {
  // Send to analytics service
  if (process.env.NODE_ENV === 'production') {
    // Google Analytics 4
    gtag('event', metric.name, {
      event_category: 'Web Vitals',
      event_label: metric.id,
      value: Math.round(metric.name === 'CLS' ? metric.value * 1000 : metric.value),
    });
  }
};

// Initialize monitoring
getCLS(reportWebVitals);
getFID(reportWebVitals);
getFCP(reportWebVitals);
getLCP(reportWebVitals);
getTTFB(reportWebVitals);
```

## Related Guides

- [Component Patterns](./component-patterns.md)
- [State Management](./state-management.md)
- [Testing Performance](./testing-performance.md)