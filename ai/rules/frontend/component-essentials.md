# Component Essentials - Frontend Development Quick Reference

## Basic Component Structure

```typescript
import React, { memo, useCallback, useMemo } from 'react';
import { clsx } from 'clsx';

// 1. Props Interface (always export)
export interface ComponentProps {
  children?: React.ReactNode;
  className?: string;
  variant?: 'primary' | 'secondary';
  onAction?: (data: string) => void;
  isLoading?: boolean;
  disabled?: boolean;
}

// 2. Component with memoization
const Component: React.FC<ComponentProps> = ({
  children,
  className,
  variant = 'primary',
  onAction,
  isLoading = false,
  disabled = false,
  ...restProps
}) => {
  const classes = useMemo(() => clsx(
    'base-classes',
    { 'variant-primary': variant === 'primary' },
    className
  ), [className, variant]);

  const handleClick = useCallback((e: React.MouseEvent) => {
    if (disabled || isLoading) return;
    onAction?.(e.currentTarget.value);
  }, [disabled, isLoading, onAction]);

  return (
    <div className={classes} onClick={handleClick} {...restProps}>
      {children}
    </div>
  );
};

export default memo(Component);
```

## Import Conventions & Error Boundaries

```typescript
// Use @ alias for all internal imports
import { ComponentName } from '@/components/ComponentName';
import type { UploadResult } from '@/types';

// Always wrap components for resilience
<ErrorBoundary fallback={<div>Loading failed</div>}>
  <YourComponent />
</ErrorBoundary>
```

## Performance Patterns

```typescript
// 1. Always use memo
const Component = memo(({ data }: Props) => {
  // Component logic
});

// 2. Memoize callbacks and calculations
const handleSubmit = useCallback((data: FormData) => {
  submitData(data);
}, [submitData]);

const processedData = useMemo(() => {
  return data.map(item => transform(item));
}, [data]);

// 3. Early returns for loading/error states
if (isLoading) return <LoadingSpinner />;
if (error) return <ErrorMessage error={error} />;
```

## Event Types & Styling

```typescript
// Event handler types
const handleSubmit = (e: React.FormEvent<HTMLFormElement>) => e.preventDefault();
const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => setValue(e.target.value);
const handleClick = (e: React.MouseEvent<HTMLButtonElement>) => e.stopPropagation();

// Conditional styling with clsx
import { clsx } from 'clsx';
const classes = clsx(
  'base-classes',
  { 'bg-caylent-green text-white': variant === 'primary' },
  className
);
```

## Props Patterns

```typescript
// Base props
interface BaseProps {
  className?: string;
  children?: React.ReactNode;
  'data-testid'?: string;
}

// Extending HTML attributes
interface ButtonProps extends BaseProps,
  Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, 'className'> {
  variant?: 'primary' | 'secondary';
  isLoading?: boolean;
}

// Generic component props
interface ListProps<T> extends BaseProps {
  items: T[];
  renderItem: (item: T) => React.ReactNode;
  onItemClick?: (item: T) => void;
}
```

## State Handling & Accessibility

```typescript
// Early returns for states
if (isLoading) return <LoadingSpinner />;
if (error) return <ErrorMessage error={error} onRetry={refetch} />;
if (!data?.length) return <EmptyState title="No items" />;

// Accessibility patterns
<button type="button" aria-label="Close" data-testid="close-btn">
  <span aria-hidden="true">&times;</span>
</button>

<label htmlFor="email">
  Email
  <input id="email" type="email" aria-describedby="email-error" />
</label>
{hasError && <div id="email-error" role="alert">{errorMessage}</div>}
```

## Comprehensive Guides

- **[Complete Component Patterns](/docs/frontend/component-patterns.md)** - Advanced implementations, compound components, performance patterns
- **[TypeScript Essentials](./typescript-essentials.md)** - Type definitions and interfaces
- **[Testing Essentials](./testing-essentials.md)** - Testing patterns and utilities

---

**Core Requirements:**
- Use `@/` imports for all internal modules
- Wrap components with `React.memo()` for performance
- Include `ErrorBoundary` for resilience
- Use `useCallback`/`useMemo` for optimization
- Follow semantic HTML and ARIA standards
- Add `data-testid` for reliable testing
- Export prop interfaces for reuse
- Handle loading/error/empty states consistently
