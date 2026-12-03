package com.mxw.uifl.controls.yiZhi
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.spirit.SpiritColor;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.RotateComponent;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class YiZhiCell extends Sprite
   {
      
      private var _bgSkin:Sprite;
      
      private var _overSkin:Sprite;
      
      private var _state:int = 2;
      
      private var _yiZhiData:YiZhiData;
      
      private var _icon:Sprite;
      
      private var _toolTip:MToolTip;
      
      public var position:int;
      
      private var _nameLabel:MLabel;
      
      private var _levelLabel:MLabel;
      
      private var _selected:Boolean;
      
      public function YiZhiCell()
      {
         super();
         this.createChildren();
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler);
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler);
         addEventListener(MouseEvent.MOUSE_DOWN,this.downHandler);
         addEventListener(MouseEvent.MOUSE_UP,this.upHandler);
      }
      
      public function forbidCell(param1:int) : void
      {
         this._state = 1;
         this.clear();
         if(this._overSkin.parent)
         {
            removeChild(this._overSkin);
         }
         var _loc2_:String = CN.replaceString(LangUtil.get("YIZHI_CELL_OPEN_TOOLTIP"),param1);
         this._toolTip = MToolTipText.createToolTip(API.stage,this,_loc2_);
         this._icon = new UISwfMovieClipAgent("UISwf_yizhiPack_feng",true).mcIgnoreLoading;
         addChildAt(this._icon,1);
      }
      
      override public function get width() : Number
      {
         return 64;
      }
      
      public function destroy() : void
      {
         removeEventListener(MouseEvent.ROLL_OUT,this.outHandler);
         removeEventListener(MouseEvent.ROLL_OVER,this.overHandler);
         removeEventListener(MouseEvent.MOUSE_DOWN,this.downHandler);
         removeEventListener(MouseEvent.MOUSE_UP,this.upHandler);
         this.clear();
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function clear() : void
      {
         this._nameLabel.text = " ";
         this._levelLabel.text = " ";
         this.removeIcon();
         this.destroyTooltip();
      }
      
      private function downHandler(param1:MouseEvent) : void
      {
         if(Boolean(this._yiZhiData) && Boolean(this._icon))
         {
            DragManager.getInstance().createDragDataProxy(stage,RotateComponent(this._icon).source as MovieClip,this._yiZhiData,this.name);
         }
      }
      
      public function get state() : int
      {
         return this._state;
      }
      
      public function get yiZhiData() : YiZhiData
      {
         return this._yiZhiData;
      }
      
      private function createChildren() : void
      {
         this._bgSkin = new UISwfMovieClipAgent("UISwf_yizhiPack_cellSkin",true).mcIgnoreLoading;
         addChild(this._bgSkin);
         this._overSkin = new UISwfMovieClipAgent("UISwf_yizhiPack_cellOverSkin",true).mcIgnoreLoading;
         addChild(this._overSkin);
         this._overSkin.visible = false;
         this._nameLabel = BaseUtil.getLabel("");
         this._nameLabel.adjustContent = false;
         this._nameLabel.align = "center";
         this._nameLabel.width = 64;
         this._nameLabel.y = 32;
         addChild(this._nameLabel);
         this._nameLabel.mouseChildren = this._nameLabel.mouseEnabled = false;
         this._levelLabel = BaseUtil.getLabel("");
         this._levelLabel.adjustContent = false;
         this._levelLabel.align = "center";
         this._levelLabel.width = 64;
         this._levelLabel.y = 46;
         addChild(this._levelLabel);
         this._levelLabel.mouseChildren = this._levelLabel.mouseEnabled = false;
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         this._overSkin.visible = this._selected;
      }
      
      private function removeIcon() : void
      {
         if(Boolean(this._icon) && this._icon is RotateComponent)
         {
            RotateComponent(this._icon).stop();
         }
         if(Boolean(this._icon) && Boolean(this._icon.parent))
         {
            this._icon.parent.removeChild(this._icon);
         }
         this._icon = null;
      }
      
      private function setToolTip() : void
      {
         this.destroyTooltip();
         this._toolTip = YiZhiTip.createToolTip2(API.stage,this,this._yiZhiData);
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this._overSkin.visible = true;
      }
      
      public function unLockCell() : void
      {
         if(this._state == 2)
         {
            return;
         }
         this._state = 2;
         this.removeIcon();
         this._bgSkin.visible = true;
         addChildAt(this._overSkin,1);
      }
      
      override public function get height() : Number
      {
         return 64;
      }
      
      public function lockCell() : void
      {
         this._state = 0;
         this.clear();
         this._bgSkin.visible = false;
         this._icon = new UISwfMovieClipAgent("UISwf_BailianCopy_Lack",true).mcIgnoreLoading;
         this._icon.x = -10;
         this._icon.y = -16;
         addChildAt(this._icon,1);
      }
      
      private function drawYiZhi() : void
      {
         this.removeIcon();
         var _loc1_:ByteArrayImage = new ByteArrayImage();
         _loc1_.data = this._yiZhiData.iconInfo;
         this._icon = new RotateComponent(_loc1_);
         RotateComponent(this._icon).speed = this._yiZhiData.speed;
         this._icon.x = this._icon.y = 4;
         addChildAt(this._icon,1);
         this._nameLabel.color = this._levelLabel.color = this._yiZhiData.textColor;
         this._nameLabel.text = this._yiZhiData.name;
         this._levelLabel.text = "Lv." + this._yiZhiData.level;
      }
      
      public function set yiZhiData(param1:YiZhiData) : void
      {
         this._state = 2;
         this._bgSkin.visible = true;
         this._yiZhiData = param1;
         if(param1)
         {
            this.drawYiZhi();
            this.setToolTip();
         }
         else
         {
            this.clear();
         }
      }
      
      private function upHandler(param1:MouseEvent) : void
      {
         if(this.position == 0)
         {
            return;
         }
         if(DragManager.getInstance().dragSource == this.name || this._state != 2)
         {
            DragManager.getInstance().removeDragDataProxy();
            return;
         }
         var _loc2_:YiZhiData = DragManager.getInstance().dragData;
         if(_loc2_)
         {
            if(!this._yiZhiData)
            {
               if(_loc2_.color == SpiritColor.YELLOW && this.position < 0)
               {
                  MDialog.showMessageDialog(LangUtil.get("YIZHI_YELLOW_NOT_CHUAN_DAI"),stage);
                  return;
               }
               API.client.requestSpirit_move(_loc2_.slot,this.position);
            }
            else
            {
               YiZhiManager.getInstance().rongHeYiZhi(this._yiZhiData,_loc2_);
            }
         }
         DragManager.getInstance().removeDragDataProxy();
      }
      
      private function destroyTooltip() : void
      {
         if(this._toolTip)
         {
            this._toolTip.removeTip();
         }
         this._toolTip = null;
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
         this._overSkin.visible = param1;
      }
   }
}

