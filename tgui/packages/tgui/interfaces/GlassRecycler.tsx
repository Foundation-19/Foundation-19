import { useBackend } from '../backend';
import { Box, Button, Section } from '../components';
import { Window } from '../layouts';

type ProductData = {
  name: string;
  type: string;
  cost: number;
};

type GlassRecyclerData = {
  glassAmt: number;
  products: ProductData[];
};

export const GlassRecycler = (props, context) => {
  const { act, data } = useBackend<GlassRecyclerData>(context);
  const products = data.products || [];
  return (
    <Window
      theme="scp_terminal"
      title="Glass Recycler"
      width={360}
      height={480}>
      <Window.Content scrollable>
        <Section title="Stored Glass">
          <Box bold>
            Glass: {data.glassAmt} {data.glassAmt === 1 ? 'unit' : 'units'}
          </Box>
        </Section>
        <Section title="Products">
          {products.map((product) => (
            <Box key={product.type} mb={1}>
              <Button
                fluid
                disabled={data.glassAmt < product.cost}
                onClick={() => act('create', { type: product.type })}>
                {product.name} ({product.cost}{' '}
                {product.cost === 1 ? 'unit' : 'units'})
              </Button>
            </Box>
          ))}
        </Section>
      </Window.Content>
    </Window>
  );
};
