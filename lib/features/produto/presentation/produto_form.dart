import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatadores.dart';
import '../../../core/utils/mascaras.dart';
import '../../../core/widgets/campo_bento.dart';
import '../../../core/widgets/imagem_produto.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/produto_model.dart';
import '../domain/dados_cadastrais_produto.dart';

/// Formulário de dados cadastrais do produto, compartilhado entre o
/// cadastro e a edição (KAN-23): validação e máscara monetária ficam
/// num lugar só.
///
/// Com [inicial], os campos já vêm preenchidos com os dados do produto.
class ProdutoForm extends StatefulWidget {
  const ProdutoForm({
    required this.textoBotao,
    required this.salvando,
    required this.onSalvar,
    this.inicial,
    this.complemento,
    super.key,
  });

  final ProdutoModel? inicial;
  final String textoBotao;
  final bool salvando;
  final ValueChanged<DadosCadastraisProduto> onSalvar;
  final Widget? complemento;

  @override
  State<ProdutoForm> createState() => _ProdutoFormState();
}

class _ProdutoFormState extends State<ProdutoForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.inicial?.nome);
  late final _marca = TextEditingController(text: widget.inicial?.marca);
  late final _categoria = TextEditingController(
    text: widget.inicial?.categoria,
  );
  late final _preco = TextEditingController(
    text: widget.inicial == null
        ? ''
        : formatarValorEditavel(widget.inicial!.preco),
  );
  late final _custoAtual = TextEditingController(
    text: formatarValorEditavel(widget.inicial?.custoAtual ?? 0),
  );
  late final _estoqueMinimo = TextEditingController(
    text: '${widget.inicial?.estoqueMinimo ?? 10}',
  );

  @override
  void dispose() {
    _nome.dispose();
    _marca.dispose();
    _categoria.dispose();
    _preco.dispose();
    _custoAtual.dispose();
    _estoqueMinimo.dispose();
    super.dispose();
  }

  void _salvar() {
    if (widget.salvando || !_formKey.currentState!.validate()) return;
    widget.onSalvar(
      DadosCadastraisProduto(
        nome: _nome.text.trim(),
        marca: _marca.text.trim(),
        categoria: _categoria.text.trim(),
        preco: lerValorMonetario(_preco.text)!,
        custoAtual: lerValorMonetario(_custoAtual.text) ?? 0,
        estoqueMinimo: int.parse(_estoqueMinimo.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  sliver: switch (widget.complemento) {
                    null => SliverFillRemaining(
                      hasScrollBody: false,
                      child: _campos(),
                    ),
                    final complemento => SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.lg,
                        children: [
                          IntrinsicHeight(child: _campos()),
                          complemento,
                        ],
                      ),
                    ),
                  },
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.all(AppSpacing.md),
            child: PrimaryButton(
              texto: widget.textoBotao,
              carregando: widget.salvando,
              onPressed: _salvar,
            ),
          ),
        ],
      ),
    );
  }

  Widget _campos() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        CampoBento(
          rotulo: 'Nome',
          icone: Icons.inventory_2_outlined,
          controller: _nome,
          textCapitalization: TextCapitalization.sentences,
          validator: (v) => _obrigatorio(v, 'Informe o nome.'),
        ),
        Expanded(
          flex: 2,
          child: _linha(
            ImagemProduto(produto: widget.inicial, raio: AppSpacing.radiusMd),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: CampoBento(
                    rotulo: 'Marca',
                    icone: Icons.sell_outlined,
                    controller: _marca,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => _obrigatorio(v, 'Informe a marca.'),
                  ),
                ),
                Expanded(
                  child: CampoBento(
                    rotulo: 'Categoria',
                    icone: Icons.category_outlined,
                    controller: _categoria,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) => _obrigatorio(v, 'Informe a categoria.'),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: _linha(
            CampoBento(
              rotulo: 'Preço de venda',
              icone: Icons.payments_outlined,
              controller: _preco,
              prefixo: r'R$ ',
              destaque: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              formatador: valorMonetarioFormatter,
              validator: (v) {
                final valor = lerValorMonetario(v ?? '');
                if (valor == null) return 'Informe o preço.';
                if (valor <= 0) return 'O preço deve ser maior que zero.';
                return null;
              },
            ),
            CampoBento(
              rotulo: 'Custo atual',
              icone: Icons.shopping_bag_outlined,
              controller: _custoAtual,
              prefixo: r'R$ ',
              destaque: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              formatador: valorMonetarioFormatter,
              validator: (v) {
                final valor = lerValorMonetario(v ?? '');
                if (valor == null) return 'Informe o custo.';
                if (valor < 0) return 'O custo não pode ser negativo.';
                return null;
              },
            ),
          ),
        ),
        CampoBento(
          rotulo: 'Estoque mínimo',
          icone: Icons.warning_amber_rounded,
          controller: _estoqueMinimo,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onSubmitted: _salvar,
          validator: (v) {
            final valor = int.tryParse(v ?? '');
            if (valor == null) return 'Informe o estoque mínimo.';
            if (valor < 0) return 'O estoque mínimo não pode ser negativo.';
            return null;
          },
        ),
      ],
    );
  }

  Widget _linha(Widget esquerda, Widget direita) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      Expanded(child: esquerda),
      Expanded(child: direita),
    ],
  );

  static String? _obrigatorio(String? valor, String mensagem) =>
      (valor == null || valor.trim().isEmpty) ? mensagem : null;
}
