package com.mxw.uifl.controls.huodong.kuafuchongzhi
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.PicTool;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class ChargePrizeItemCell extends MCell
   {
      
      private var lockedIcon:Sprite;
      
      public var countLabel:MLabel;
      
      public var background:Sprite;
      
      private var equipAnimationF:MovieClip;
      
      private var _cellType:int;
      
      private var aptitudeIcon:Sprite;
      
      public function ChargePrizeItemCell(param1:int)
      {
         super();
         this.useHandCursor = this.buttonMode = true;
         if(param1 == 0)
         {
            this.background = new MGrid_background();
         }
         else
         {
            this.background = new UISwfMovieClipAgent("UISwf_KuaFuCharge_cell" + param1.toString(),true).mcIgnoreLoading as Sprite;
            this.background.width = this.background.height = 54;
         }
         addChild(this.background);
         this.countLabel = new MGlowLabel();
         this.countLabel.setPosition(0,21);
         this.countLabel.adjustContent = false;
         this.countLabel.align = "right";
         this.countLabel.width = this.background.width - 2;
         this.countLabel.color = 16777215;
         addChild(this.countLabel);
         this.countLabel.text = "";
      }
      
      public function setPetData(param1:Object) : void
      {
         if(param1)
         {
            value = param1;
            this.countLabel.text = value.count > 1 ? value.count : "";
         }
      }
      
      public function setPic() : void
      {
         if(value)
         {
            if(Boolean(value.hasOwnProperty("itemId")) && value.itemId < 1000)
            {
               icon = new PortraitHead(true,width - 4,height - 4,PortraitHead.TYPE_PET);
               PortraitHead(icon).skin = value.itemId;
            }
            else
            {
               icon = PicTool.getItemPic(value.id,PicTool.ICON);
            }
            if(icon)
            {
               setIcon(true);
            }
            if(value.hasOwnProperty("aptitude"))
            {
               switch(value.aptitude)
               {
                  case CocoEquip.APTITUDE_BLUE:
                     this.aptitudeIcon = new EquipAptitudeGreenF();
                     break;
                  case CocoEquip.APTITUDE_GREEN:
                     this.aptitudeIcon = new EquipAptitudeBlueF();
                     break;
                  case CocoEquip.APTITUDE_PURPLE:
                     this.aptitudeIcon = new EquipAptitudePurpleF();
               }
               if(this.aptitudeIcon)
               {
                  this.aptitudeIcon.x = this.aptitudeIcon.y = -1;
                  this.aptitudeIcon.mouseChildren = this.aptitudeIcon.mouseEnabled = false;
                  addChild(this.aptitudeIcon);
               }
               if(value.aptitude == CocoEquip.APTITUDE_PURPLE)
               {
                  this.equipAnimationF = new EquipAnimationF();
                  this.equipAnimationF.x = this.equipAnimationF.y = 3;
                  this.equipAnimationF.mouseChildren = this.equipAnimationF.mouseEnabled = false;
                  addChild(this.equipAnimationF);
               }
            }
            if(value.hasOwnProperty("canTrade"))
            {
               if(!value.canTrade)
               {
                  this.lockedIcon = new LockedIcon();
                  this.lockedIcon.x = 3;
                  this.lockedIcon.y = 40 - this.lockedIcon.height - 3;
                  addChild(this.lockedIcon);
               }
            }
         }
      }
      
      public function setCompensatoryCellValue(param1:*) : void
      {
         var _loc2_:String = null;
         if(param1)
         {
            value = param1;
            this.countLabel.text = "";
            _loc2_ = "";
            if(param1.cash > 0)
            {
               _loc2_ += CN.COIN + "：" + param1.cash;
            }
            if(param1.cashBind > 0)
            {
               if(_loc2_)
               {
                  _loc2_ += "<br/>";
               }
               _loc2_ += CN.DIANJUAN + param1.cashBind;
            }
            if(param1.meso > 0)
            {
               if(_loc2_)
               {
                  _loc2_ += "<br/>";
               }
               _loc2_ += CN.MONEY + param1.meso;
            }
            itemTooltip = MToolTipText.createToolTip(stage,this,_loc2_);
         }
      }
      
      override public function setCellValue(param1:*) : void
      {
         if(param1)
         {
            value = param1;
            this.countLabel.text = value.count > 1 ? value.count : "";
            this.showToolTip();
         }
      }
      
      override public function removeData() : void
      {
         this.removeToolTip();
         super.removeData();
      }
      
      override public function showToolTip() : void
      {
         itemTooltip = MToolTipItem.createToolTip(stage,this,value,API.dataCenter.getEquipedItemById(value.id));
      }
      
      public function removeToolTip() : void
      {
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
      }
      
      override protected function __showIcon(param1:Event) : void
      {
         icon.mouseEnabled = false;
         this.background.addChild(icon);
      }
   }
}

