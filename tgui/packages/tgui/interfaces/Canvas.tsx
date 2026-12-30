import { Component, createRef } from 'inferno';
import { useBackend } from '../backend';
import { Box, Button, Flex } from '../components';
import { Window } from '../layouts';

type PointData = {
  color: string;
  x: number;
  y: number;
};

type PaintCanvasProps = {
  drawing_color?: string | null;
  editable?: boolean;
  height?: number;
  imageHeight?: number;
  imageWidth?: number;
  onCanvasModifiedHandler?: (data: PointData[]) => void;
  value?: string[][];
  width?: number;
};

const normalizeGrid = (data: string[][]): string[][] =>
  data.map((inner) => inner.map((v) => String(v).toLowerCase()));

const toMassPaintFormat = (data: PointData[]) =>
  data.map((p) => ({ x: p.x + 1, y: p.y + 1 })); // 1-based index dm side

class PaintCanvas extends Component<PaintCanvasProps> {
  canvasRef: any;
  baseImageData: string[][] = [];
  modifiedElements: PointData[] = [];
  drawing = false;
  drawing_color = '#000000';

  constructor(props: PaintCanvasProps) {
    super(props);
    this.canvasRef = createRef();
    this.handleStartDrawing = this.handleStartDrawing.bind(this);
    this.handleDrawing = this.handleDrawing.bind(this);
    this.handleEndDrawing = this.handleEndDrawing.bind(this);
  }

  componentDidMount() {
    this.prepareCanvas();
    this.syncCanvas();
  }

  componentDidUpdate() {
    if (
      this.props.value !== undefined &&
      JSON.stringify(this.baseImageData) !==
        JSON.stringify(normalizeGrid(this.props.value))
    ) {
      this.syncCanvas();
    }
  }

  prepareCanvas() {
    const canvas = this.canvasRef.current;
    if (!canvas) {
      return;
    }
    const ctx = canvas.getContext('2d');
    const width = this.props.width || canvas.width || 360;
    const height = this.props.height || canvas.height || 360;
    const x_resolution = this.props.imageWidth || 36;
    const y_resolution = this.props.imageHeight || 36;
    const x_scale = Math.round(width / x_resolution);
    const y_scale = Math.round(height / y_resolution);
    ctx?.setTransform(1, 0, 0, 1, 0, 0);
    ctx?.scale(x_scale, y_scale); // This clears the canvas.
  }

  syncCanvas() {
    if (this.props.value === undefined) {
      return;
    }
    this.baseImageData = normalizeGrid(this.props.value);
    this.modifiedElements = [];

    const canvas = this.canvasRef.current;
    if (!canvas) {
      return;
    }
    const ctx = canvas.getContext('2d');
    if (!ctx) {
      return;
    }
    for (let x = 0; x < this.baseImageData.length; x++) {
      const element = this.baseImageData[x];
      for (let y = 0; y < element.length; y++) {
        ctx.fillStyle = element[y];
        ctx.fillRect(x, y, 1, 1);
      }
    }
  }

  eventToCoords(event: any) {
    const canvas = this.canvasRef.current;
    const width = this.props.width || canvas.width || 360;
    const height = this.props.height || canvas.height || 360;
    const x_resolution = this.props.imageWidth || 36;
    const y_resolution = this.props.imageHeight || 36;
    const x_scale = Math.round(width / x_resolution);
    const y_scale = Math.round(height / y_resolution);
    const x = Math.floor(event.offsetX / x_scale);
    const y = Math.floor(event.offsetY / y_scale);
    return { x, y };
  }

  handleStartDrawing(event: any) {
    if (
      !this.props.editable ||
      this.props.drawing_color === undefined ||
      this.props.drawing_color === null
    ) {
      return;
    }
    this.modifiedElements = [];
    this.drawing = true;
    this.drawing_color = this.props.drawing_color;
    const coords = this.eventToCoords(event);
    this.drawPoint(coords.x, coords.y, this.drawing_color);
  }

  drawPoint(x: number, y: number, color: string) {
    let p: PointData = { x, y, color };
    this.modifiedElements.push(p);
    const canvas = this.canvasRef.current;
    if (!canvas) {
      return;
    }
    const ctx = canvas.getContext('2d');
    if (!ctx) {
      return;
    }
    ctx.fillStyle = color;
    ctx.fillRect(x, y, 1, 1);
  }

  handleDrawing(event: any) {
    if (!this.drawing) {
      return;
    }
    const coords = this.eventToCoords(event);
    this.drawPoint(coords.x, coords.y, this.drawing_color);
  }

  handleEndDrawing() {
    if (!this.drawing) {
      return;
    }
    this.drawing = false;
    if (this.props.onCanvasModifiedHandler !== undefined) {
      this.props.onCanvasModifiedHandler(this.modifiedElements);
    }
  }

  render() {
    const {
      value,
      width = 300,
      height = 300,
      imageWidth = 36,
      imageHeight = 36,
      ...rest
    } = this.props;
    return (
      <canvas
        ref={this.canvasRef}
        width={width}
        height={height}
        {...rest}
        onMouseDown={this.handleStartDrawing}
        onMouseMove={this.handleDrawing}
        onMouseUp={this.handleEndDrawing}
        onMouseOut={this.handleEndDrawing}>
        Canvas failed to render.
      </canvas>
    );
  }
}

const getImageSize = (value: string[][]) => {
  const width = value.length;
  const height = width !== 0 ? value[0].length : 0;
  return [width, height];
};

type PaletteColor = {
  color: string;
  is_selected: boolean;
};

type CanvasData = {
  author: string | null;
  date: string | null;
  editable: boolean;
  finalized: boolean;
  grid: string[][];
  medium: string | null;
  name: string;
  paint_tool_color: string | null;
  paint_tool_palette: PaletteColor[] | null;
  patron: string | null;
  px_per_unit: number;
  show_plaque: boolean;
};

export const Canvas = (props, context) => {
  const { act, data } = useBackend<CanvasData>(context);
  const grid = data.grid || [];
  const [width, height] = getImageSize(grid);
  const scaled_width = width * data.px_per_unit;
  const scaled_height = height * data.px_per_unit;
  const average_plaque_height = 90;
  const palette_height = 36;
  return (
    <Window
      title={data.name}
      width={scaled_width + 72}
      height={
        scaled_height +
        75 +
        (data.show_plaque ? average_plaque_height : 0) +
        (data.editable && data.paint_tool_palette ? palette_height : 0)
      }>
      <Window.Content>
        <Box textAlign="center">
          <PaintCanvas
            value={grid}
            imageWidth={width}
            imageHeight={height}
            width={scaled_width}
            height={scaled_height}
            drawing_color={data.paint_tool_color}
            onCanvasModifiedHandler={(changed) =>
              act('paint', { data: toMassPaintFormat(changed) })
            }
            editable={data.editable}
          />
          <Flex align="center" justify="center" direction="column">
            {!!data.editable && !!data.paint_tool_palette && (
              <Flex.Item>
                {data.paint_tool_palette.map((element, index) => (
                  <Button
                    key={`${index}`}
                    backgroundColor={element.color}
                    style={{
                      width: '24px',
                      height: '24px',
                      borderStyle: 'solid',
                      borderColor: element.is_selected ? 'lightblue' : 'black',
                      borderWidth: '2px',
                    }}
                    onClick={() =>
                      act('select_color', {
                        selected_color: element.color,
                      })
                    }
                  />
                ))}
              </Flex.Item>
            )}
            {!data.finalized && (
              <Flex.Item>
                <Button.Confirm
                  onClick={() => act('finalize')}
                  content="Finalize"
                />
              </Flex.Item>
            )}
            {!!data.finalized && !!data.show_plaque && (
              <Flex.Item
                basis="content"
                p={2}
                width="60%"
                textColor="black"
                textAlign="left"
                backgroundColor="white"
                style={{ borderStyle: 'inset' }}>
                <Box mb={1} fontSize="18px" bold>
                  {data.name}
                </Box>
                <Box bold>
                  {data.author}
                  {!!data.date &&
                    ` - ${new Date(data.date).getFullYear()}`}
                </Box>
                <Box italic>{data.medium}</Box>
                <Box italic>
                  {!!data.patron && `Sponsored by ${data.patron} `}
                  <Button
                    icon="hand-holding-usd"
                    color="transparent"
                    iconColor="black"
                    onClick={() => act('patronage')}
                  />
                </Box>
              </Flex.Item>
            )}
          </Flex>
        </Box>
      </Window.Content>
    </Window>
  );
};
