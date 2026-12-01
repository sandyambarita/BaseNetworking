struct ProductRow: View {
    var product: Product

    var body: some View {
        HStack {
            Text(product.id.description)
            Text(product.title)
        }
        .font(.title2)
        .padding(40)
    }
}