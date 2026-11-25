package com.mxw.uifl.base.controls.tips
{
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;

   /** Places a tooltip next to the mouse; one taller than three quarters of the screen keeps its size, is cut to that height and scrolls with the mouse wheel. */
   public class TipScroll
   {

      private static const MAX_HEIGHT_SHARE:Number = 0.75;

      private static const MOUSE_OFFSET_X:int = 10;

      private static const MOUSE_OFFSET_Y:int = 20;

      private static const WHEEL_STEP:int = 14;

      private static const BAR_WIDTH:int = 4;

      private static const BAR_MIN_HEIGHT:int = 24;

      private static const BAR_COLOUR:uint = 0xFFD966;

      private static const BAR_ALPHA:Number = 0.8;

      private static const BAR_INSET:int = 2;

      private static const WHEEL_PRIORITY:int = 100;

      private static var states:Dictionary = new Dictionary(true);

      private static var wheelContainer:DisplayObjectContainer;

      public static function place(tip:Sprite, container:DisplayObjectContainer, screenWidth:int, screenHeight:int) : void
      {
         if(container == null)
         {
            return;
         }
         var state:TipScrollState = stateOf(tip);
         state.container = container;
         state.screenWidth = screenWidth;
         state.screenHeight = screenHeight;
         tip.scrollRect = null;
         tip.scaleX = tip.scaleY = 1;
         if(state.bar.parent)
         {
            tip.removeChild(state.bar);
         }
         var full:Rectangle = tip.getChildAt(0).getBounds(tip);
         var visibleHeight:Number = Math.min(full.height,screenHeight * MAX_HEIGHT_SHARE);
         state.maxOffset = full.height - visibleHeight;
         state.offset = Math.max(0,Math.min(state.offset,state.maxOffset));
         if(state.maxOffset > 0)
         {
            tip.scrollRect = new Rectangle(full.x,full.y + state.offset,full.width,visibleHeight);
            drawBar(state,full,visibleHeight);
            tip.addChild(state.bar);
            listenForTheWheel(container);
         }
         moveNextToMouse(tip,container,full.width,visibleHeight,screenWidth,screenHeight);
      }

      private static function moveNextToMouse(tip:Sprite, container:DisplayObjectContainer, width:Number, height:Number, screenWidth:int, screenHeight:int) : void
      {
         tip.x = Math.max(0,Math.min(container.mouseX + MOUSE_OFFSET_X,screenWidth - width));
         tip.y = Math.max(0,Math.min(container.mouseY + MOUSE_OFFSET_Y,screenHeight - height));
      }

      private static function drawBar(state:TipScrollState, full:Rectangle, visibleHeight:Number) : void
      {
         var barHeight:Number = Math.max(BAR_MIN_HEIGHT,visibleHeight * visibleHeight / full.height);
         var travel:Number = visibleHeight - barHeight;
         state.bar.graphics.clear();
         state.bar.graphics.beginFill(BAR_COLOUR,BAR_ALPHA);
         state.bar.graphics.drawRoundRect(0,0,BAR_WIDTH,barHeight,BAR_WIDTH,BAR_WIDTH);
         state.bar.graphics.endFill();
         state.bar.x = full.x + full.width - BAR_WIDTH - BAR_INSET;
         state.bar.y = full.y + state.offset + travel * state.offset / state.maxOffset;
      }

      private static function listenForTheWheel(container:DisplayObjectContainer) : void
      {
         if(wheelContainer == container)
         {
            return;
         }
         if(wheelContainer)
         {
            wheelContainer.removeEventListener(MouseEvent.MOUSE_WHEEL,onWheel,true);
         }
         wheelContainer = container;
         container.addEventListener(MouseEvent.MOUSE_WHEEL,onWheel,true,WHEEL_PRIORITY);
      }

      private static function onWheel(event:MouseEvent) : void
      {
         var tip:* = null;
         var state:TipScrollState = null;
         for(tip in states)
         {
            state = states[tip];
            if(tip.parent && state.maxOffset > 0)
            {
               state.offset -= event.delta * WHEEL_STEP;
               place(tip,state.container,state.screenWidth,state.screenHeight);
               event.stopImmediatePropagation();
            }
         }
      }

      private static function stateOf(tip:Sprite) : TipScrollState
      {
         if(states[tip] == null)
         {
            states[tip] = new TipScrollState();
         }
         return states[tip];
      }
   }
}

import flash.display.DisplayObjectContainer;
import flash.display.Sprite;

class TipScrollState
{

   public var offset:Number = 0;

   public var maxOffset:Number = 0;

   public var bar:Sprite = new Sprite();

   public var container:DisplayObjectContainer;

   public var screenWidth:int;

   public var screenHeight:int;
}
