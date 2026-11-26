"use client";

import { useMemo } from "react";
import ProductDetailViewPure from "@/app/products/[id]/ProductDetailView";
import {
  products,
  getProduct,
  getRelatedProducts,
  Product,
} from "@/data/productData";
import type { ComponentProps, ProductItemFields } from "./shared/types";

type ProductDetailViewProps = ComponentProps & { fields?: ProductItemFields };

export const Default = ({ fields }: ProductDetailViewProps) => {
  // Graceful fallback when rendering has no datasource selected
  if (!fields && typeof window !== "undefined") {
    const fallbackProduct = getProduct("1");
    return (
      <ProductDetailViewPure
        product={fallbackProduct}
        relatedProducts={getRelatedProducts(fallbackProduct.relatedProductIds)}
      />
    );
  }

  // Resolve base product from ProductId, Sku, or Slug
  const productId = fields?.ProductId?.value || "";
  const sku = fields?.Sku?.value || "";
  const slug = fields?.Slug?.value || "";

  const product: Product = useMemo(() => {
    // 1. Find matching static product by id, sku, or slug
    let baseProduct = productId ? getProduct(productId) : null;
    if (!baseProduct && sku) {
      baseProduct = products.find((p) => p.sku === sku) || null;
    }
    if (!baseProduct && slug) {
      baseProduct = getProduct(slug);
    }
    if (!baseProduct) {
      baseProduct = getProduct("1");
    }

    if (!fields) return baseProduct;

    // 2. Parse Image
    let primaryImage = baseProduct.image;
    if (typeof fields.Image?.value === "string" && fields.Image.value) {
      primaryImage = fields.Image.value;
    } else if (
      fields.Image &&
      typeof fields.Image === "object" &&
      "value" in fields.Image &&
      (fields.Image.value as { src?: string })?.src
    ) {
      primaryImage = (fields.Image.value as { src: string }).src;
    }

    // 3. Parse Gallery
    let gallery = baseProduct.gallery;
    if (fields.GalleryJson?.value) {
      try {
        const parsed = JSON.parse(fields.GalleryJson.value);
        if (Array.isArray(parsed) && parsed.length > 0) {
          gallery = parsed;
        }
      } catch {
        // Fall back to base gallery
      }
    }

    // 4. Parse Features (newline-delimited text)
    let features = baseProduct.features;
    if (fields.Features?.value) {
      features = fields.Features.value
        .split("\n")
        .map((f) => f.trim())
        .filter(Boolean);
    }

    // 5. Parse Specifications
    let specifications = baseProduct.specifications;
    if (fields.SpecificationsJson?.value) {
      try {
        const parsed = JSON.parse(fields.SpecificationsJson.value);
        if (parsed && typeof parsed === "object") {
          specifications = parsed;
        }
      } catch {
        // Fall back to base specs
      }
    }

    // 6. Parse numeric metrics
    const rawPrice = fields.Price?.value;
    const price = rawPrice ? Number(rawPrice) || baseProduct.price : baseProduct.price;

    const rawRating = fields.Rating?.value;
    const rating = rawRating ? Number(rawRating) || baseProduct.rating : baseProduct.rating;

    const rawReviews = fields.ReviewsCount?.value;
    const reviewsCount = rawReviews ? Number(rawReviews) || baseProduct.reviewsCount : baseProduct.reviewsCount;

    return {
      ...baseProduct,
      id: productId || baseProduct.id,
      sku: sku || baseProduct.sku,
      title: fields.Title?.value || baseProduct.title,
      price,
      priceDisplay: fields.PriceDisplay?.value || baseProduct.priceDisplay,
      oldPriceDisplay: fields.OldPriceDisplay?.value || baseProduct.oldPriceDisplay,
      category: fields.Category?.value || baseProduct.category,
      productType: (fields.ProductType?.value as Product["productType"]) || baseProduct.productType,
      rating,
      reviewsCount,
      stock: (fields.Stock?.value as Product["stock"]) || baseProduct.stock,
      badge: (fields.Badge?.value as Product["badge"]) || baseProduct.badge,
      image: primaryImage,
      gallery,
      shortDescription: fields.ShortDescription?.value || baseProduct.shortDescription,
      fullDescription: fields.FullDescription?.value || baseProduct.fullDescription,
      features,
      specifications,
      coachTip: fields.CoachTip?.value || baseProduct.coachTip,
      relatedProductIds: baseProduct.relatedProductIds,
    };
  }, [fields, productId, sku, slug]);

  // 7. Resolve Related Products
  const relatedProducts = useMemo(() => {
    if (fields?.RelatedProducts) {
      if (
        typeof fields.RelatedProducts === "object" &&
        "value" in fields.RelatedProducts &&
        typeof fields.RelatedProducts.value === "string"
      ) {
        const ids = fields.RelatedProducts.value.split(",").map((s) => s.trim()).filter(Boolean);
        const rel = getRelatedProducts(ids);
        if (rel.length > 0) return rel;
      } else if (Array.isArray(fields.RelatedProducts) && fields.RelatedProducts.length > 0) {
        const ids = fields.RelatedProducts.map((item) => item.fields?.ProductId?.value || item.id).filter(Boolean);
        const rel = getRelatedProducts(ids);
        if (rel.length > 0) return rel;
      }
    }
    return getRelatedProducts(product.relatedProductIds || []);
  }, [fields?.RelatedProducts, product.relatedProductIds]);

  return <ProductDetailViewPure product={product} relatedProducts={relatedProducts} />;
};
