# React Component Templates

Complete React component templates for consistent development patterns.

> **Quick Reference**: [React Essentials](/agents/rules/frontend/essentials.md)

## Available Templates

### Basic Component (`basic-component.tsx`)
Minimal React component with TypeScript, suitable for simple UI elements.

**Features:**
- TypeScript interface
- Functional component with props
- Basic styling with CSS modules
- Export pattern

**Usage:**
```bash
cp basic-component.tsx src/components/MyComponent.tsx
# Customize interface and implementation
```

### Advanced Component (`advanced-component.tsx`)
Full-featured component with state management, hooks, and testing.

**Features:**
- Complex TypeScript interfaces
- State management with hooks
- Event handlers and callbacks
- Performance optimization (memo, useCallback)
- Error boundaries
- Accessibility features

### Form Component (`form-component.tsx`)
Form handling with validation and submission patterns.

**Features:**
- Form validation with react-hook-form
- Error handling and display
- Submission states
- Accessibility compliance

### List Component (`list-component.tsx`)
Data display component with sorting, filtering, and pagination.

**Features:**
- Virtualization for large datasets
- Search and filter functionality
- Sorting capabilities
- Loading and error states

## Testing Templates

### Component Test (`component.test.tsx`)
Comprehensive testing template using React Testing Library.

### Hook Test (`hook.test.ts`)
Custom hook testing patterns.

### Integration Test (`integration.test.tsx`)
Component integration testing with mocked dependencies.

## Configuration Templates

### Vite Config (`vite.config.ts`)
Optimized Vite configuration for React development.

### TypeScript Config (`tsconfig.json`)
Strict TypeScript configuration for React projects.

### ESLint Config (`.eslintrc.js`)
Code quality and consistency rules for React/TypeScript.

## Usage Guidelines

1. **Choose Template**: Select based on component complexity
2. **Copy Template**: Copy to your project directory
3. **Customize**: Update interfaces, names, and implementation
4. **Test**: Run provided tests and add specific test cases
5. **Reference**: Check [React Essentials](/agents/rules/frontend/essentials.md) for quick patterns

## Related Resources

- [React Essentials](/agents/rules/frontend/essentials.md) - Quick patterns and fixes
- [Frontend Development Guide](/docs/guides/frontend-guide.md) - Comprehensive React development
- [Component Architecture](/docs/architecture/frontend-design.md) - Design principles
- [Testing Guide](/docs/guides/frontend-testing.md) - Testing strategies

---

**Template Standards:**
- All templates include TypeScript interfaces
- Components use functional syntax with hooks  
- Error handling and loading states included
- Accessibility features implemented
- Performance optimizations applied