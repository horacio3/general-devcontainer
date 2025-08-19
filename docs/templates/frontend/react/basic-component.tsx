import React, { memo } from 'react';
import { clsx } from 'clsx';
import styles from './Component.module.css';

// 1. Props Interface - Always export for reuse
export interface ComponentProps {
  /**
   * Content to display inside the component
   */
  children?: React.ReactNode;
  
  /**
   * Additional CSS class names
   */
  className?: string;
  
  /**
   * Visual variant of the component
   */
  variant?: 'primary' | 'secondary' | 'danger';
  
  /**
   * Whether the component is disabled
   */
  disabled?: boolean;
  
  /**
   * Click handler
   */
  onClick?: (event: React.MouseEvent<HTMLDivElement>) => void;
  
  /**
   * Additional props to pass to the underlying element
   */
  [key: string]: unknown;
}

/**
 * Component Description
 * 
 * Basic reusable component following React best practices.
 * Supports theming, accessibility, and performance optimization.
 */
const Component: React.FC<ComponentProps> = ({
  children,
  className,
  variant = 'primary',
  disabled = false,
  onClick,
  ...restProps
}) => {
  // 2. Compute CSS classes
  const classes = clsx(
    styles.component,
    styles[variant],
    {
      [styles.disabled]: disabled,
    },
    className
  );

  // 3. Event handlers
  const handleClick = (event: React.MouseEvent<HTMLDivElement>) => {
    if (disabled) return;
    onClick?.(event);
  };

  // 4. Render with proper accessibility
  return (
    <div
      className={classes}
      onClick={handleClick}
      role={onClick ? 'button' : undefined}
      tabIndex={onClick && !disabled ? 0 : undefined}
      aria-disabled={disabled}
      {...restProps}
    >
      {children}
    </div>
  );
};

// 5. Export with memo for performance
export default memo(Component);

// 6. Display name for debugging
Component.displayName = 'Component';