# Implementation Plan: Transform Anywear into Fotor-like Photo Editor with Nanobanana Prompts

## Overview
Transform the current fashion styling app into a comprehensive photo editing platform similar to Fotor, with emphasis on template-based generation, mutual prompts, and accessible advanced features without requiring pro membership. The app will allow users to visualize products (like coats, suits, jeans) from promotional emails on themselves.

## Phase 1: Core Architecture Updates

### 1.1 Add Template System
**Files to Create:**
- `anywear/Models/Template.swift` - Template data model
- `anywear/Services/TemplateService.swift` - Template management service
- `anywear/Repositories/TemplateRepository.swift` - Template data storage

**Implementation Steps:**
1. Create Template model with properties:
   - id, name, category, description, previewImage, prompt, tags
   - aspectRatio, difficultyLevel, isPremium
2. Implement TemplateService for CRUD operations
3. Add local template storage with sample templates

### 1.2 Enhance Prompt System
**Files to Modify:**
- `anywear/Services/GeminiService.swift` - Add template-based generation
- `anywear/ViewModels/StyleViewModel.swift` - Extend with prompt management

**Files to Create:**
- `anywear/Models/Prompt.swift` - Custom prompt model
- `anywear/Services/PromptService.swift` - Prompt management service
- `anywear/Repositories/PromptRepository.swift` - Prompt storage

### 1.3 Nanobanana Community Integration
**Files to Create:**
- `anywear/Models/CommunityPrompt.swift` - Shared prompt model
- `anywear/Services/CommunityService.swift` - Community API integration
- `anywear/Views/Community/CommunityHubView.swift` - Community interface

## Phase 2: UI Redesign

### 2.1 Redesign Main Navigation
**Files to Modify:**
- `anywear/Views/MainTabView.swift` - Update tab structure
- `anywear/Views/HomeView.swift` - Enhanced home screen

**New Tabs Structure:**
1. Home - Featured templates and quick actions
2. Templates - Browse template categories
3. Prompts - Popular and custom prompts
4. Create - Custom creation tools
5. Community - Nanobanana hub
6. History - Previous creations
7. Profile - User account/settings

### 2.2 Template Gallery Interface
**Files to Create:**
- `anywear/Views/Templates/TemplateGalleryView.swift` - Main gallery view
- `anywear/Views/Templates/TemplateCategoryView.swift` - Category browsing
- `anywear/Views/Templates/TemplateDetailView.swift` - Template details
- `anywear/Views/Components/TemplateCard.swift` - Template display component

### 2.3 Prompt Management Interface
**Files to Create:**
- `anywear/Views/Prompts/PromptListView.swift` - Browse prompts
- `anywear/Views/Prompts/PromptBuilderView.swift` - Custom prompt creation
- `anywear/Views/Prompts/PromptDetailView.swift` - Prompt details
- `anywear/Views/Components/PromptCard.swift` - Prompt display component

## Phase 3: Product Visualization Features

### 3.1 Email Integration
**Files to Create:**
- `anywear/Services/EmailParserService.swift` - Parse product info from emails
- `anywear/Views/Email/EmailImportView.swift` - Email content import interface
- `anywear/Models/Product.swift` - Product data model

### 3.2 Product Visualization
**Files to Modify:**
- `anywear/Services/GeminiService.swift` - Enhanced product prompting
- `anywear/ViewModels/PhotoViewModel.swift` - Add product visualization mode

**Files to Create:**
- `anywear/Views/Product/ProductVisualizationView.swift` - Product try-on interface
- `anywear/Views/Product/ProductSelectorView.swift` - Select products to try

## Phase 4: Free Advanced Features

### 4.1 Basic Editing Tools
**Files to Create:**
- `anywear/Views/Editor/BasicEditorView.swift` - Simple editing interface
- `anywear/Services/EditService.swift` - Basic editing operations
- `anywear/Views/Components/EditToolbar.swift` - Editing tools toolbar

### 4.2 Watermark System
**Files to Create:**
- `anywear/Services/WatermarkService.swift` - Add watermarks to limited features
- `anywear/Views/Components/WatermarkView.swift` - Watermark overlay component

## Phase 5: Implementation Details

### 5.1 Data Models

#### Template Model (`Template.swift`)
```swift
struct Template: Identifiable, Codable {
    let id = UUID()
    let name: String
    let category: String
    let description: String
    let prompt: String
    let tags: [String]
    let aspectRatio: CGSize
    let difficultyLevel: DifficultyLevel
    let isPremium: Bool
    let previewImageName: String?

    enum DifficultyLevel: String, Codable {
        case beginner, intermediate, advanced
    }
}
```

#### Prompt Model (`Prompt.swift`)
```swift
struct Prompt: Identifiable, Codable {
    let id = UUID()
    let text: String
    let category: String
    let tags: [String]
    let createdAt: Date
    let isFavorite: Bool
    let usageCount: Int
}
```

#### Community Prompt Model (`CommunityPrompt.swift`)
```swift
struct CommunityPrompt: Identifiable, Codable {
    let id = UUID()
    let text: String
    let author: String
    let likes: Int
    let comments: [Comment]
    let createdAt: Date
    let tags: [String]

    struct Comment: Codable {
        let author: String
        let text: String
        let createdAt: Date
    }
}
```

### 5.2 Service Layers

#### Template Service (`TemplateService.swift`)
```swift
final class TemplateService {
    static let shared = TemplateService()
    private let repository = TemplateRepository()

    func getTemplates(by category: String) -> [Template] {
        return repository.getTemplates(by: category)
    }

    func searchTemplates(query: String) -> [Template] {
        return repository.searchTemplates(query: query)
    }

    func getFeaturedTemplates() -> [Template] {
        return repository.getFeaturedTemplates()
    }

    func applyTemplate(_ template: Template, to image: UIImage, completion: @escaping (Result<UIImage, Error>) -> Void) {
        // Implementation
    }
}
```

#### Prompt Service (`PromptService.swift`)
```swift
final class PromptService {
    static let shared = PromptService()
    private let repository = PromptRepository()

    func getPopularPrompts() -> [Prompt] {
        return repository.getPopularPrompts()
    }

    func getFavoritePrompts() -> [Prompt] {
        return repository.getFavorites()
    }

    func savePrompt(_ prompt: Prompt) {
        repository.save(prompt)
    }

    func generateFromPrompt(_ prompt: String, image: UIImage, completion: @escaping (Result<UIImage, Error>) -> Void) {
        // Implementation
    }
}
```

### 5.3 Key UI Components

#### Template Card (`TemplateCard.swift`)
```swift
struct TemplateCard: View {
    let template: Template
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                // Preview image
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.secondary.opacity(0.2))
                    .frame(height: 120)
                    .overlay(
                        AsyncImage(url: URL(string: template.previewImageName ?? "")) { image in
                            image.resizable().aspectRatio(contentMode: .fill)
                        } placeholder: {
                            ProgressView()
                        }
                    )

                Text(template.name)
                    .font(.headline)

                Text(template.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)

                HStack {
                    ForEach(template.tags.prefix(2), id: \.self) { tag in
                        Text(tag)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(4)
                    }

                    Spacer()

                    if template.isPremium {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)
                            .font(.caption)
                    }
                }
            }
            .padding(8)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}
```

## Phase 6: Sample Content Creation

### 6.1 Create Template Categories
- Fashion/Style Templates
- Social Media Templates
- Marketing/Business Templates
- Creative/Artistic Templates
- Fun/Entertainment Templates

### 6.2 Seed Popular Prompts
- Based on gpt4o-image-prompts repository
- Curated for photo editing use cases
- Categorized by type and difficulty

### 6.3 Sample Product Templates
- Downcoats/Jackets
- Leisure suits
- Jeans/Pants
- Shirts/Tops
- Accessories

## Phase 7: Testing and Optimization

### 7.1 Unit Tests
- TemplateService tests
- PromptService tests
- CommunityService tests
- Data model tests

### 7.2 UI Tests
- Template gallery navigation
- Prompt creation flow
- Product visualization workflow
- Community features

### 7.3 Performance Optimization
- Image caching improvements
- API call optimization
- Memory usage monitoring
- Loading state handling

## Timeline

### Week 1-2: Core Architecture
- Template system implementation
- Enhanced prompt system
- Data models and repositories

### Week 3-4: UI Redesign
- Main navigation overhaul
- Template gallery interface
- Prompt management views

### Week 5-6: Product Visualization
- Email integration
- Product try-on features
- Visualization enhancements

### Week 7-8: Free Features & Polish
- Basic editing tools
- Watermark system
- UI polishing and optimization

## Success Metrics

1. User engagement with templates (usage rate > 60%)
2. Prompt creation/adoption rate (> 40% of users)
3. Community participation (> 25% monthly active users)
4. Session duration increase (target: 2x current)
5. User retention improvement (7-day retention > 40%)

This implementation will transform anywear from a simple fashion styling app into a comprehensive photo editing platform that addresses the user's need for visualizing products from promotional emails while maintaining accessibility for all users.