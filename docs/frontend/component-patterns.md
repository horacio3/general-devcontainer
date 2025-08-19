# React Component Patterns - Comprehensive Guide

## Complete Component Implementation Examples

### Advanced Component Structure Template

```typescript
import React, { memo, useCallback, useMemo, forwardRef } from 'react';
import { clsx } from 'clsx';
import type { ComponentProps, Ref } from '@/types';

// Complete props interface with all patterns
export interface AdvancedComponentProps {
  // Content props
  children?: React.ReactNode;
  title?: string;
  description?: React.ReactNode;
  
  // Styling props
  className?: string;
  variant?: 'primary' | 'secondary' | 'outline' | 'ghost';
  size?: 'sm' | 'md' | 'lg';
  fullWidth?: boolean;
  
  // Interaction props
  onClick?: (event: React.MouseEvent) => void;
  onFocus?: (event: React.FocusEvent) => void;
  onBlur?: (event: React.FocusEvent) => void;
  
  // State props
  isLoading?: boolean;
  isDisabled?: boolean;
  isSelected?: boolean;
  hasError?: boolean;
  
  // Accessibility props
  'aria-label'?: string;
  'aria-describedby'?: string;
  'data-testid'?: string;
  
  // Generic data handling
  data?: Record<string, unknown>;
}

// Forward ref pattern for DOM access
const AdvancedComponent = forwardRef<HTMLDivElement, AdvancedComponentProps>(({
  children,
  title,
  description,
  className,
  variant = 'primary',
  size = 'md',
  fullWidth = false,
  onClick,
  onFocus,
  onBlur,
  isLoading = false,
  isDisabled = false,
  isSelected = false,
  hasError = false,
  'aria-label': ariaLabel,
  'aria-describedby': ariaDescribedBy,
  'data-testid': testId,
  data,
  ...restProps
}, ref) => {
  // Complex styling computation
  const componentClasses = useMemo(() => clsx(
    // Base styles
    'relative inline-flex items-center justify-center',
    'font-medium text-center transition-all duration-200',
    'focus:outline-none focus:ring-2 focus:ring-offset-2',
    
    // Size variants
    {
      'px-3 py-1.5 text-sm': size === 'sm',
      'px-4 py-2 text-base': size === 'md',
      'px-6 py-3 text-lg': size === 'lg',
    },
    
    // Color variants
    {
      'bg-caylent-green text-white hover:bg-caylent-green-dark': variant === 'primary' && !isDisabled,
      'bg-gray-600 text-white hover:bg-gray-700': variant === 'secondary' && !isDisabled,
      'border border-gray-300 bg-white text-gray-700 hover:bg-gray-50': variant === 'outline' && !isDisabled,
      'text-gray-700 hover:bg-gray-100': variant === 'ghost' && !isDisabled,
    },
    
    // State classes
    {
      'w-full': fullWidth,
      'opacity-50 cursor-not-allowed': isDisabled || isLoading,
      'ring-2 ring-caylent-green': isSelected,
      'border-red-500 text-red-700': hasError && variant === 'outline',
      'bg-red-50': hasError && variant !== 'outline',
    },
    
    className
  ), [className, variant, size, fullWidth, isDisabled, isLoading, isSelected, hasError]);

  // Memoized event handlers
  const handleClick = useCallback((event: React.MouseEvent<HTMLDivElement>) => {
    if (isDisabled || isLoading) {
      event.preventDefault();
      return;
    }
    onClick?.(event);
  }, [isDisabled, isLoading, onClick]);

  const handleKeyDown = useCallback((event: React.KeyboardEvent) => {
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault();
      if (!isDisabled && !isLoading) {
        onClick?.(event as any);
      }
    }
  }, [isDisabled, isLoading, onClick]);

  // Loading content
  const loadingSpinner = useMemo(() => (
    <div className="flex items-center space-x-2">
      <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-current" />
      <span>Loading...</span>
    </div>
  ), []);

  // Main content
  const content = useMemo(() => {
    if (isLoading) return loadingSpinner;
    
    return (
      <>
        {title && <h3 className="font-semibold">{title}</h3>}
        {children}
        {description && (
          <p className="text-sm text-gray-600 mt-1">{description}</p>
        )}
      </>
    );
  }, [isLoading, loadingSpinner, title, children, description]);

  return (
    <div
      ref={ref}
      className={componentClasses}
      onClick={handleClick}
      onFocus={onFocus}
      onBlur={onBlur}
      onKeyDown={handleKeyDown}
      role={onClick ? 'button' : undefined}
      tabIndex={onClick && !isDisabled ? 0 : undefined}
      aria-label={ariaLabel}
      aria-describedby={ariaDescribedBy}
      aria-disabled={isDisabled}
      aria-busy={isLoading}
      data-testid={testId}
      data-component="advanced-component"
      {...restProps}
    >
      {content}
    </div>
  );
});

AdvancedComponent.displayName = 'AdvancedComponent';

export default memo(AdvancedComponent);
```

### Generic List Component

```typescript
import React, { memo, useCallback, useMemo } from 'react';
import { clsx } from 'clsx';

interface ListProps<T> {
  items: T[];
  keyExtractor: (item: T, index: number) => string | number;
  renderItem: (item: T, index: number) => React.ReactNode;
  renderEmpty?: () => React.ReactNode;
  renderHeader?: () => React.ReactNode;
  renderFooter?: () => React.ReactNode;
  onItemClick?: (item: T, index: number) => void;
  className?: string;
  itemClassName?: string;
  isLoading?: boolean;
  hasError?: boolean;
  errorMessage?: string;
  'data-testid'?: string;
}

function GenericList<T>({
  items,
  keyExtractor,
  renderItem,
  renderEmpty,
  renderHeader,
  renderFooter,
  onItemClick,
  className,
  itemClassName,
  isLoading = false,
  hasError = false,
  errorMessage,
  'data-testid': testId,
}: ListProps<T>) {
  const handleItemClick = useCallback((item: T, index: number) => {
    return (event: React.MouseEvent) => {
      event.preventDefault();
      onItemClick?.(item, index);
    };
  }, [onItemClick]);

  const listClasses = useMemo(() => clsx(
    'space-y-2',
    {
      'opacity-50': isLoading,
      'border border-red-300 bg-red-50': hasError,
    },
    className
  ), [className, isLoading, hasError]);

  if (isLoading) {
    return (
      <div className={listClasses} data-testid={testId}>
        <div className="flex items-center justify-center py-8">
          <div className="animate-spin rounded-full h-6 w-6 border-b-2 border-caylent-green" />
          <span className="ml-2 text-gray-600">Loading items...</span>
        </div>
      </div>
    );
  }

  if (hasError) {
    return (
      <div className={listClasses} data-testid={testId} role="alert">
        <div className="text-red-700 p-4">
          <h3 className="font-semibold">Error loading items</h3>
          <p className="text-sm mt-1">{errorMessage || 'An error occurred'}</p>
        </div>
      </div>
    );
  }

  if (items.length === 0) {
    return (
      <div className={listClasses} data-testid={testId}>
        {renderEmpty ? renderEmpty() : (
          <div className="text-center py-8 text-gray-500">
            <p>No items to display</p>
          </div>
        )}
      </div>
    );
  }

  return (
    <div className={listClasses} data-testid={testId}>
      {renderHeader?.()}
      <ul className="space-y-1" role="list">
        {items.map((item, index) => {
          const key = keyExtractor(item, index);
          return (
            <li
              key={key}
              className={clsx(
                'transition-colors duration-150',
                {
                  'cursor-pointer hover:bg-gray-50': onItemClick,
                },
                itemClassName
              )}
              onClick={onItemClick ? handleItemClick(item, index) : undefined}
              role={onItemClick ? 'button' : 'listitem'}
              tabIndex={onItemClick ? 0 : undefined}
            >
              {renderItem(item, index)}
            </li>
          );
        })}
      </ul>
      {renderFooter?.()}
    </div>
  );
}

export default memo(GenericList) as typeof GenericList;
```

### Form Component Patterns

```typescript
import React, { memo, useCallback, useMemo, useId } from 'react';
import { clsx } from 'clsx';

interface FormFieldProps {
  label: string;
  htmlFor?: string;
  required?: boolean;
  error?: string;
  helpText?: string;
  children: React.ReactNode;
  className?: string;
}

const FormField: React.FC<FormFieldProps> = ({
  label,
  htmlFor,
  required = false,
  error,
  helpText,
  children,
  className,
}) => {
  const fieldId = useId();
  const inputId = htmlFor || fieldId;
  const errorId = `${inputId}-error`;
  const helpId = `${inputId}-help`;

  const fieldClasses = useMemo(() => clsx(
    'space-y-2',
    className
  ), [className]);

  return (
    <div className={fieldClasses}>
      <label
        htmlFor={inputId}
        className={clsx(
          'block text-sm font-medium',
          error ? 'text-red-700' : 'text-gray-700'
        )}
      >
        {label}
        {required && <span className="text-red-500 ml-1">*</span>}
      </label>
      
      <div className="relative">
        {React.cloneElement(children as React.ReactElement, {
          id: inputId,
          'aria-describedby': clsx({
            [errorId]: error,
            [helpId]: helpText,
          }),
          'aria-invalid': !!error,
          className: clsx(
            'mt-1 block w-full rounded-md border-gray-300 shadow-sm',
            'focus:border-caylent-green focus:ring-caylent-green',
            {
              'border-red-300 focus:border-red-500 focus:ring-red-500': error,
            },
            (children as React.ReactElement).props.className
          ),
        })}
      </div>

      {error && (
        <p id={errorId} className="text-sm text-red-600" role="alert">
          {error}
        </p>
      )}

      {helpText && !error && (
        <p id={helpId} className="text-sm text-gray-500">
          {helpText}
        </p>
      )}
    </div>
  );
};

export default memo(FormField);
```

## Advanced Patterns

### Compound Components

```typescript
interface TabsContextValue {
  activeTab: string;
  setActiveTab: (tab: string) => void;
}

const TabsContext = React.createContext<TabsContextValue | null>(null);

const useTabs = () => {
  const context = useContext(TabsContext);
  if (!context) {
    throw new Error('Tabs components must be used within a Tabs provider');
  }
  return context;
};

// Main Tabs component
interface TabsProps {
  defaultTab?: string;
  activeTab?: string;
  onTabChange?: (tab: string) => void;
  children: React.ReactNode;
  className?: string;
}

const Tabs: React.FC<TabsProps> = ({
  defaultTab,
  activeTab: controlledActiveTab,
  onTabChange,
  children,
  className,
}) => {
  const [internalActiveTab, setInternalActiveTab] = useState(defaultTab || '');
  
  const activeTab = controlledActiveTab ?? internalActiveTab;
  
  const setActiveTab = useCallback((tab: string) => {
    if (controlledActiveTab === undefined) {
      setInternalActiveTab(tab);
    }
    onTabChange?.(tab);
  }, [controlledActiveTab, onTabChange]);

  const value = useMemo(() => ({
    activeTab,
    setActiveTab,
  }), [activeTab, setActiveTab]);

  return (
    <TabsContext.Provider value={value}>
      <div className={clsx('w-full', className)}>
        {children}
      </div>
    </TabsContext.Provider>
  );
};

// Tab List component
const TabList: React.FC<{ children: React.ReactNode; className?: string }> = ({
  children,
  className,
}) => (
  <div
    role="tablist"
    className={clsx(
      'flex space-x-1 border-b border-gray-200',
      className
    )}
  >
    {children}
  </div>
);

// Tab component
interface TabProps {
  value: string;
  children: React.ReactNode;
  disabled?: boolean;
}

const Tab: React.FC<TabProps> = ({ value, children, disabled = false }) => {
  const { activeTab, setActiveTab } = useTabs();
  const isActive = activeTab === value;

  const handleClick = useCallback(() => {
    if (!disabled) {
      setActiveTab(value);
    }
  }, [disabled, setActiveTab, value]);

  return (
    <button
      role="tab"
      aria-selected={isActive}
      aria-controls={`tabpanel-${value}`}
      disabled={disabled}
      onClick={handleClick}
      className={clsx(
        'px-4 py-2 text-sm font-medium rounded-t-lg',
        'focus:outline-none focus:ring-2 focus:ring-caylent-green',
        {
          'bg-white text-caylent-green border-b-2 border-caylent-green': isActive,
          'text-gray-500 hover:text-gray-700 hover:bg-gray-50': !isActive && !disabled,
          'text-gray-400 cursor-not-allowed': disabled,
        }
      )}
    >
      {children}
    </button>
  );
};

// Export compound component
Tabs.List = TabList;
Tabs.Tab = Tab;
Tabs.Panel = TabPanel;

export default Tabs;
```

### Performance Optimization Patterns

```typescript
// Virtual scrolling for large lists
import { FixedSizeList } from 'react-window';

interface VirtualListProps<T> {
  items: T[];
  height: number;
  itemHeight: number;
  renderItem: ({ index, style }: { index: number; style: React.CSSProperties }) => React.ReactNode;
}

function VirtualList<T>({ items, height, itemHeight, renderItem }: VirtualListProps<T>) {
  return (
    <FixedSizeList
      height={height}
      itemCount={items.length}
      itemSize={itemHeight}
      itemData={items}
    >
      {renderItem}
    </FixedSizeList>
  );
}

// Intersection Observer for infinite scrolling
const useInfiniteScroll = (callback: () => void) => {
  const [isFetching, setIsFetching] = useState(false);
  
  useEffect(() => {
    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting && !isFetching) {
          setIsFetching(true);
          callback();
        }
      },
      { threshold: 1.0 }
    );

    const sentinel = document.querySelector('#scroll-sentinel');
    if (sentinel) observer.observe(sentinel);

    return () => observer.disconnect();
  }, [callback, isFetching]);

  return [isFetching, setIsFetching] as const;
};
```

## Testing Patterns

See [Component Testing Guide](./component-testing.md) for comprehensive testing examples including:
- Unit testing with React Testing Library
- Integration testing patterns
- Accessibility testing
- Performance testing
- Visual regression testing

## Related Guides

- [Performance Optimization Guide](./performance-optimization.md)
- [Accessibility Implementation Guide](./accessibility-guide.md) 
- [State Management Patterns](./state-management.md)
- [Error Handling Patterns](./error-handling.md)