package com.mxw.uifl.controls.friends
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.Style;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.buddy.BuddyMemeber;
   
   public class ShituItemRenderer extends FriendItemRenderer
   {
      
      public function ShituItemRenderer()
      {
         super();
      }
      
      override public function set data(param1:Object) : void
      {
         _data = param1 as BuddyMemeber;
         if(_icon)
         {
            this.removeChild(_icon);
            _icon = null;
         }
         if(_data.face > 0)
         {
            _icon = new PortraitHead(true,20,20,PortraitHead.TYPE_CHAR);
            _icon.skin = _data.face;
            _icon.x = 15;
            _icon.y = 13;
            addChild(_icon);
         }
         if(_data.isPeiOu)
         {
            _nameLabel.htmlText = "<font color=\'#fff000\'>" + LangUtil.get("FRIEND_FUQI") + "</font>" + _data.name.toString();
         }
         else
         {
            _nameLabel.text = _data.name.toString();
         }
         if(API.dataCenter.stats.level < ShituList.LIMIT_LEVEL)
         {
            if(_data.type == 1)
            {
               _jobLanel.text = LangUtil.get("SHITU_ITEM_RENDERER_TEXT_1");
            }
            else
            {
               _jobLanel.text = LangUtil.get("SHITU_ITEM_RENDERER_TEXT_2");
            }
         }
         else
         {
            _jobLanel.text = LangUtil.get("SHITU_ITEM_RENDERER_TEXT_3");
         }
         _levelLabel.text = _data.level.toString();
         if(!_data.isOnline)
         {
            this.filters = Style.getDisableFilter();
         }
         else
         {
            this.filters = [];
         }
      }
   }
}

