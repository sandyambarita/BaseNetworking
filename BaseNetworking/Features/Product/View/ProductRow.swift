//
//  ProductRow.swift
//  BaseNetworking
//
//  Created by Macbook Pro on 18/11/26.
//

import SwiftUI

struct ProductRow: View {
    let product: Product

    var body: some View {
        HStack {
            AsyncImage(url: URL(string: product.thumbnail)) { phase in
                switch phase {
                case .empty:
                    Color.gray
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                case .failure:
                    Color.gray
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 100, height: 100)

            VStack(alignment: .leading) {
                Text(product.title)
                    .bold()
                Text(product.category.capitalized)
                Text("$\(product.price, specifier: "%.2f")")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
        }
        .font(.title2)
    }
}

#Preview {
    List {
        ProductRow(product: .example)
    }
}
